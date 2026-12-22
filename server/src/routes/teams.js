const express = require('express');
const router = express.Router();
const { db } = require('../db/db');
const { authenticate } = require('../middleware/auth');
const { requireRole } = require('../middleware/rbac');

const isoNow = () => new Date().toISOString();

function canManageTeam(team, userId) {
  return team.owner_user_id === userId;
}

// GET /api/teams - list all teams
router.get('/', authenticate, async (req, res) => {
  try {
    const teams = await db.all(`
      SELECT t.id, t.slug, t.name, t.tag, t.logo_url AS "logoUrl", t.description, t.region,
             t.created_at AS "createdAt", t.updated_at AS "updatedAt",
             u.display_name AS "ownerName",
             (SELECT COUNT(*) FROM team_members tm WHERE tm.team_id = t.id) AS "memberCount"
      FROM teams t
      JOIN users u ON t.owner_user_id = u.id
      ORDER BY t.created_at DESC
    `);
    return res.json(teams);
  } catch (err) {
    console.error('teams list error:', err);
    return res.status(500).json({ error: 'Failed to fetch teams' });
  }
});

// GET /api/teams/:id - get team details with members
router.get('/:id', authenticate, async (req, res) => {
  try {
    const team = await db.get(`
      SELECT t.id, t.slug, t.name, t.tag, t.logo_url AS "logoUrl", t.description, t.region,
             t.created_at AS "createdAt", t.updated_at AS "updatedAt",
             t.owner_user_id AS "ownerUserId",
             u.display_name AS "ownerName"
      FROM teams t
      JOIN users u ON t.owner_user_id = u.id
      WHERE t.id = $1
    `, req.params.id);

    if (!team) {
      return res.status(404).json({ error: 'Team not found' });
    }

    const members = await db.all(`
      SELECT u.id, u.username, u.display_name AS "displayName", tm.role, tm.joined_at AS "joinedAt"
      FROM team_members tm
      JOIN users u ON tm.user_id = u.id
      WHERE tm.team_id = $1
      ORDER BY CASE tm.role WHEN 'owner' THEN 1 WHEN 'manager' THEN 2 WHEN 'captain' THEN 3 ELSE 4 END, tm.joined_at
    `, req.params.id);

    return res.json({ ...team, members });
  } catch (err) {
    console.error('team detail error:', err);
    return res.status(500).json({ error: 'Failed to fetch team details' });
  }
});

// POST /api/teams - create a new team (authenticated player)
router.post('/', authenticate, async (req, res) => {
  try {
    const { name, tag, description, region, logoUrl } = req.body;

    if (!name || !tag) {
      return res.status(400).json({ error: 'Name and tag are required' });
    }

    const userId = req.user.sub;

    const existingMember = await db.get(
      `SELECT 1 FROM team_members WHERE user_id = $1`,
      userId
    );
    if (existingMember) {
      return res.status(409).json({ error: 'You are already a member of a team' });
    }

    const slug = `${name.toLowerCase().replace(/\s+/g, '-')}-${Date.now().toString(36)}`;
    const now = isoNow();

    const result = await db.get(`
      INSERT INTO teams (name, slug, tag, description, region, logo_url, owner_user_id, created_at, updated_at)
      VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
      RETURNING id
    `, name, slug, tag, description || '', region || null, logoUrl || null, userId, now, now);

    const teamId = Number(result.id);

    await db.query(`
      INSERT INTO team_members (team_id, user_id, role, joined_at)
      VALUES ($1, $2, 'owner', $3)
    `, [teamId, userId, now]);

    return res.status(201).json({ teamId, slug });
  } catch (err) {
    console.error('team create error:', err);
    return res.status(500).json({ error: 'Failed to create team' });
  }
});

// POST /api/teams/:id/invite - invite a member (owner or manager)
router.post('/:id/invite', authenticate, async (req, res) => {
  try {
    const { userId } = req.body;
    const teamId = req.params.id;
    const actorId = req.user.sub;

    if (!userId) {
      return res.status(400).json({ error: 'userId is required' });
    }

    const team = await db.get(`SELECT owner_user_id FROM teams WHERE id = $1`, teamId);
    if (!team) {
      return res.status(404).json({ error: 'Team not found' });
    }

    const actorMember = await db.get(
      `SELECT role FROM team_members WHERE team_id = $1 AND user_id = $2`,
      teamId, actorId
    );
    if (!actorMember || !['owner', 'manager'].includes(actorMember.role)) {
      return res.status(403).json({ error: 'Only owners and managers can invite members' });
    }

    const target = await db.get(`SELECT id FROM users WHERE id = $1`, userId);
    if (!target) {
      return res.status(404).json({ error: 'User not found' });
    }

    const alreadyMember = await db.get(
      `SELECT 1 FROM team_members WHERE team_id = $1 AND user_id = $2`,
      teamId, userId
    );
    if (alreadyMember) {
      return res.status(409).json({ error: 'User is already a team member' });
    }

    const existingInvite = await db.get(
      `SELECT id FROM invitations WHERE team_id = $1 AND user_id = $2 AND status = 'pending'`,
      teamId, userId
    );
    if (existingInvite) {
      return res.status(409).json({ error: 'Invitation already pending' });
    }

    const expiresAt = new Date(Date.now() + 7 * 24 * 60 * 60 * 1000).toISOString();
    const token = require('crypto').randomBytes(24).toString('hex');

    await db.query(`
      INSERT INTO invitations (team_id, user_id, token, status, expires_at, created_at)
      VALUES ($1, $2, 'pending', $3, $4, $5)
    `, [teamId, userId, token, expiresAt, isoNow()]);

    return res.status(201).json({ message: 'Invitation sent' });
  } catch (err) {
    console.error('team invite error:', err);
    return res.status(500).json({ error: 'Failed to send invitation' });
  }
});

// POST /api/teams/invite/:token - accept an invitation via token
router.post('/invite/:token', authenticate, async (req, res) => {
  try {
    const token = req.params.token;
    const userId = req.user.sub;

    const invitation = await db.get(
      `SELECT * FROM invitations WHERE token = $1 AND status = 'pending'`,
      token
    );

    if (!invitation) {
      return res.status(404).json({ error: 'Invitation not found or already used' });
    }

    if (invitation.user_id !== userId) {
      return res.status(403).json({ error: 'This invitation is not for you' });
    }

    if (new Date() > new Date(invitation.expires_at)) {
      await db.query(`UPDATE invitations SET status = 'expired' WHERE id = $1`, [invitation.id]);
      return res.status(409).json({ error: 'Invitation has expired' });
    }

    const alreadyMember = await db.get(
      `SELECT 1 FROM team_members WHERE team_id = $1 AND user_id = $2`,
      invitation.team_id, userId
    );
    if (alreadyMember) {
      return res.status(409).json({ error: 'You are already a member of this team' });
    }

    const existingMember = await db.get(
      `SELECT 1 FROM team_members WHERE user_id = $1`,
      userId
    );
    if (existingMember) {
      return res.status(409).json({ error: 'You are already a member of a team' });
    }

    await db.transaction(async (tx) => {
      await tx.query(`INSERT INTO team_members (team_id, user_id, role, joined_at) VALUES ($1, $2, 'member', $3)`,
        [invitation.team_id, userId, isoNow()]);
      await tx.query(`UPDATE invitations SET status = 'accepted', responded_at = $1 WHERE id = $2`,
        [isoNow(), invitation.id]);
    });

    return res.json({ message: 'Invitation accepted', teamId: invitation.team_id });
  } catch (err) {
    console.error('team accept invite error:', err);
    return res.status(500).json({ error: 'Failed to accept invitation' });
  }
});

// POST /api/teams/:id/join - join team (authenticated player, must have pending invitation)
router.post('/:id/join', authenticate, async (req, res) => {
  try {
    const teamId = req.params.id;
    const userId = req.user.sub;

    const team = await db.get(`SELECT id FROM teams WHERE id = $1`, teamId);
    if (!team) {
      return res.status(404).json({ error: 'Team not found' });
    }

    const alreadyMember = await db.get(
      `SELECT 1 FROM team_members WHERE team_id = $1 AND user_id = $2`,
      teamId, userId
    );
    if (alreadyMember) {
      return res.status(409).json({ error: 'Already a member of this team' });
    }

    const existingMember = await db.get(
      `SELECT 1 FROM team_members WHERE user_id = $1`,
      userId
    );
    if (existingMember) {
      return res.status(409).json({ error: 'You are already a member of a team' });
    }

    const invitation = await db.get(
      `SELECT id FROM invitations WHERE team_id = $1 AND user_id = $2 AND status = 'pending'`,
      teamId, userId
    );
    if (!invitation) {
      return res.status(403).json({ error: 'No pending invitation for this team' });
    }

    await db.transaction(async (tx) => {
      await tx.query(`INSERT INTO team_members (team_id, user_id, role, joined_at) VALUES ($1, $2, 'member', $3)`,
        [teamId, userId, isoNow()]);
      await tx.query(`UPDATE invitations SET status = 'accepted', responded_at = $1 WHERE id = $2`,
        [isoNow(), invitation.id]);
    });

    return res.json({ message: 'Joined team successfully' });
  } catch (err) {
    console.error('team join error:', err);
    return res.status(500).json({ error: 'Failed to join team' });
  }
});

// POST /api/teams/:id/leave - leave a team (authenticated member)
router.post('/:id/leave', authenticate, async (req, res) => {
  try {
    const teamId = req.params.id;
    const userId = req.user.sub;

    const member = await db.get(
      `SELECT role FROM team_members WHERE team_id = $1 AND user_id = $2`,
      teamId, userId
    );
    if (!member) {
      return res.status(404).json({ error: 'Not a member of this team' });
    }

    if (member.role === 'owner') {
      return res.status(400).json({ error: 'Team owner cannot leave. Transfer ownership or delete the team first.' });
    }

    await db.query(`DELETE FROM team_members WHERE team_id = $1 AND user_id = $2`, [teamId, userId]);

    return res.json({ message: 'Left team successfully' });
  } catch (err) {
    console.error('team leave error:', err);
    return res.status(500).json({ error: 'Failed to leave team' });
  }
});

// DELETE /api/teams/:id - delete a team (owner only)
router.delete('/:id', authenticate, async (req, res) => {
  try {
    const teamId = req.params.id;
    const userId = req.user.sub;

    const team = await db.get(`SELECT owner_user_id FROM teams WHERE id = $1`, teamId);
    if (!team) {
      return res.status(404).json({ error: 'Team not found' });
    }

    if (team.owner_user_id !== userId) {
      return res.status(403).json({ error: 'Only the team owner can delete the team' });
    }

    await db.exec(`DELETE FROM teams WHERE id = $1`, teamId);

    return res.json({ message: 'Team deleted successfully' });
  } catch (err) {
    console.error('team delete error:', err);
    return res.status(500).json({ error: 'Failed to delete team' });
  }
});

// PUT /api/teams/:id/members/:userId/role - update member role (owner only)
router.put('/:id/members/:userId/role', authenticate, async (req, res) => {
  try {
    const teamId = req.params.id;
    const targetUserId = Number(req.params.userId);
    const actorId = req.user.sub;
    const { role } = req.body;

    if (!['owner', 'manager', 'captain', 'member'].includes(role)) {
      return res.status(400).json({ error: 'Invalid role' });
    }

    const team = await db.get(`SELECT owner_user_id FROM teams WHERE id = $1`, teamId);
    if (!team) {
      return res.status(404).json({ error: 'Team not found' });
    }

    if (team.owner_user_id !== actorId) {
      return res.status(403).json({ error: 'Only the team owner can change roles' });
    }

    const member = await db.get(
      `SELECT role FROM team_members WHERE team_id = $1 AND user_id = $2`,
      teamId, targetUserId
    );
    if (!member) {
      return res.status(404).json({ error: 'User is not a member of this team' });
    }

    if (member.role === 'owner') {
      return res.status(400).json({ error: 'Cannot change the owner role' });
    }

    await db.exec(`UPDATE team_members SET role = $1 WHERE team_id = $2 AND user_id = $3`, role, teamId, targetUserId);

    return res.json({ message: 'Role updated successfully' });
  } catch (err) {
    console.error('team role update error:', err);
    return res.status(500).json({ error: 'Failed to update role' });
  }
});

// DELETE /api/teams/:id/members/:userId - remove a member (owner or manager)
router.delete('/:id/members/:userId', authenticate, async (req, res) => {
  try {
    const teamId = req.params.id;
    const targetUserId = Number(req.params.userId);
    const actorId = req.user.sub;

    const team = await db.get(`SELECT owner_user_id FROM teams WHERE id = $1`, teamId);
    if (!team) {
      return res.status(404).json({ error: 'Team not found' });
    }

    const actorMember = await db.get(
      `SELECT role FROM team_members WHERE team_id = $1 AND user_id = $2`,
      teamId, actorId
    );
    if (!actorMember || !['owner', 'manager'].includes(actorMember.role)) {
      return res.status(403).json({ error: 'Only owners and managers can remove members' });
    }

    if (actorMember.role === 'manager') {
      const target = await db.get(
        `SELECT role FROM team_members WHERE team_id = $1 AND user_id = $2`,
        teamId, targetUserId
      );
      if (target && target.role === 'owner') {
        return res.status(403).json({ error: 'Managers cannot remove the owner' });
      }
    }

    const targetMember = await db.get(
      `SELECT 1 FROM team_members WHERE team_id = $1 AND user_id = $2`,
      teamId, targetUserId
    );
    if (!targetMember) {
      return res.status(404).json({ error: 'User is not a member of this team' });
    }

    await db.exec(`DELETE FROM team_members WHERE team_id = $1 AND user_id = $2`, teamId, targetUserId);

    return res.json({ message: 'Member removed successfully' });
  } catch (err) {
    console.error('team remove member error:', err);
    return res.status(500).json({ error: 'Failed to remove member' });
  }
});

module.exports = router;
