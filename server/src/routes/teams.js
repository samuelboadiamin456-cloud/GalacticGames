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
    const teams = db.prepare(`
      SELECT t.id, t.slug, t.name, t.tag, t.logo_url AS logoUrl, t.description, t.region,
             t.created_at AS createdAt, t.updated_at AS updatedAt,
             u.display_name AS ownerName,
             (SELECT COUNT(*) FROM team_members tm WHERE tm.team_id = t.id) AS memberCount
      FROM teams t
      JOIN users u ON t.owner_user_id = u.id
      ORDER BY t.created_at DESC
    `).all();
    return res.json(teams);
  } catch (err) {
    console.error('teams list error:', err);
    return res.status(500).json({ error: 'Failed to fetch teams' });
  }
});

// GET /api/teams/:id - get team details with members
router.get('/:id', authenticate, async (req, res) => {
  try {
    const team = db.prepare(`
      SELECT t.id, t.slug, t.name, t.tag, t.logo_url AS logoUrl, t.description, t.region,
             t.created_at AS createdAt, t.updated_at AS updatedAt,
             t.owner_user_id AS ownerUserId,
             u.display_name AS ownerName
      FROM teams t
      JOIN users u ON t.owner_user_id = u.id
      WHERE t.id = ?
    `).get(req.params.id);

    if (!team) {
      return res.status(404).json({ error: 'Team not found' });
    }

    const members = db.prepare(`
      SELECT u.id, u.username, u.display_name AS displayName, tm.role, tm.joined_at AS joinedAt
      FROM team_members tm
      JOIN users u ON tm.user_id = u.id
      WHERE tm.team_id = ?
      ORDER BY CASE tm.role WHEN 'owner' THEN 1 WHEN 'manager' THEN 2 WHEN 'captain' THEN 3 ELSE 4 END, tm.joined_at
    `).all(req.params.id);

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

    const existingMember = db.prepare(
      `SELECT 1 FROM team_members WHERE user_id = ?`
    ).get(userId);
    if (existingMember) {
      return res.status(409).json({ error: 'You are already a member of a team' });
    }

    const slug = `${name.toLowerCase().replace(/\s+/g, '-')}-${Date.now().toString(36)}`;
    const now = isoNow();

    const teamId = db.prepare(`
      INSERT INTO teams (name, slug, tag, description, region, logo_url, owner_user_id, created_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    `).run(
      name, slug, tag, description || '', region || null, logoUrl || null, userId, now, now
    ).lastInsertRowid;

    db.prepare(`
      INSERT INTO team_members (team_id, user_id, role, joined_at)
      VALUES (?, ?, 'owner', ?)
    `).run(teamId, userId, now);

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

    const team = db.prepare(`SELECT owner_user_id FROM teams WHERE id = ?`).get(teamId);
    if (!team) {
      return res.status(404).json({ error: 'Team not found' });
    }

    const actorMember = db.prepare(
      `SELECT role FROM team_members WHERE team_id = ? AND user_id = ?`
    ).get(teamId, actorId);
    if (!actorMember || !['owner', 'manager'].includes(actorMember.role)) {
      return res.status(403).json({ error: 'Only owners and managers can invite members' });
    }

    const target = db.prepare(`SELECT id FROM users WHERE id = ?`).get(userId);
    if (!target) {
      return res.status(404).json({ error: 'User not found' });
    }

    const alreadyMember = db.prepare(
      `SELECT 1 FROM team_members WHERE team_id = ? AND user_id = ?`
    ).get(teamId, userId);
    if (alreadyMember) {
      return res.status(409).json({ error: 'User is already a team member' });
    }

    const existingInvite = db.prepare(
      `SELECT id FROM invitations WHERE team_id = ? AND user_id = ? AND status = 'pending'`
    ).get(teamId, userId);
    if (existingInvite) {
      return res.status(409).json({ error: 'Invitation already pending' });
    }

    const expiresAt = new Date(Date.now() + 7 * 24 * 60 * 60 * 1000).toISOString();
    const token = require('crypto').randomBytes(24).toString('hex');

    db.prepare(`
      INSERT INTO invitations (team_id, user_id, token, status, expires_at, created_at)
      VALUES (?, ?, 'pending', ?, ?, ?)
    `).run(teamId, userId, token, expiresAt, isoNow());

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

    const invitation = db.prepare(
      `SELECT * FROM invitations WHERE token = ? AND status = 'pending'`
    ).get(token);

    if (!invitation) {
      return res.status(404).json({ error: 'Invitation not found or already used' });
    }

    if (invitation.user_id !== userId) {
      return res.status(403).json({ error: 'This invitation is not for you' });
    }

    if (new Date() > new Date(invitation.expires_at)) {
      db.prepare(`UPDATE invitations SET status = 'expired' WHERE id = ?`).run(invitation.id);
      return res.status(409).json({ error: 'Invitation has expired' });
    }

    const alreadyMember = db.prepare(
      `SELECT 1 FROM team_members WHERE team_id = ? AND user_id = ?`
    ).get(invitation.team_id, userId);
    if (alreadyMember) {
      return res.status(409).json({ error: 'You are already a member of this team' });
    }

    const existingMember = db.prepare(
      `SELECT 1 FROM team_members WHERE user_id = ?`
    ).get(userId);
    if (existingMember) {
      return res.status(409).json({ error: 'You are already a member of a team' });
    }

    db.transaction(() => {
      db.prepare(`INSERT INTO team_members (team_id, user_id, role, joined_at) VALUES (?, ?, 'member', ?)`)
        .run(invitation.team_id, userId, isoNow());
      db.prepare(`UPDATE invitations SET status = 'accepted', responded_at = ? WHERE id = ?`)
        .run(isoNow(), invitation.id);
    })();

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

    const team = db.prepare(`SELECT id FROM teams WHERE id = ?`).get(teamId);
    if (!team) {
      return res.status(404).json({ error: 'Team not found' });
    }

    const alreadyMember = db.prepare(
      `SELECT 1 FROM team_members WHERE team_id = ? AND user_id = ?`
    ).get(teamId, userId);
    if (alreadyMember) {
      return res.status(409).json({ error: 'Already a member of this team' });
    }

    const existingMember = db.prepare(
      `SELECT 1 FROM team_members WHERE user_id = ?`
    ).get(userId);
    if (existingMember) {
      return res.status(409).json({ error: 'You are already a member of a team' });
    }

    const invitation = db.prepare(
      `SELECT id FROM invitations WHERE team_id = ? AND user_id = ? AND status = 'pending'`
    ).get(teamId, userId);
    if (!invitation) {
      return res.status(403).json({ error: 'No pending invitation for this team' });
    }

    db.transaction(() => {
      db.prepare(`INSERT INTO team_members (team_id, user_id, role, joined_at) VALUES (?, ?, 'member', ?)`)
        .run(teamId, userId, isoNow());
      db.prepare(`UPDATE invitations SET status = 'accepted', responded_at = ? WHERE id = ?`)
        .run(isoNow(), invitation.id);
    })();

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

    const member = db.prepare(
      `SELECT role FROM team_members WHERE team_id = ? AND user_id = ?`
    ).get(teamId, userId);
    if (!member) {
      return res.status(404).json({ error: 'Not a member of this team' });
    }

    if (member.role === 'owner') {
      return res.status(400).json({ error: 'Team owner cannot leave. Transfer ownership or delete the team first.' });
    }

    db.prepare(`DELETE FROM team_members WHERE team_id = ? AND user_id = ?`).run(teamId, userId);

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

    const team = db.prepare(`SELECT owner_user_id FROM teams WHERE id = ?`).get(teamId);
    if (!team) {
      return res.status(404).json({ error: 'Team not found' });
    }

    if (team.owner_user_id !== userId) {
      return res.status(403).json({ error: 'Only the team owner can delete the team' });
    }

    db.prepare(`DELETE FROM teams WHERE id = ?`).run(teamId);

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

    const team = db.prepare(`SELECT owner_user_id FROM teams WHERE id = ?`).get(teamId);
    if (!team) {
      return res.status(404).json({ error: 'Team not found' });
    }

    if (team.owner_user_id !== actorId) {
      return res.status(403).json({ error: 'Only the team owner can change roles' });
    }

    const member = db.prepare(
      `SELECT role FROM team_members WHERE team_id = ? AND user_id = ?`
    ).get(teamId, targetUserId);
    if (!member) {
      return res.status(404).json({ error: 'User is not a member of this team' });
    }

    if (member.role === 'owner') {
      return res.status(400).json({ error: 'Cannot change the owner role' });
    }

    db.prepare(`UPDATE team_members SET role = ? WHERE team_id = ? AND user_id = ?`).run(role, teamId, targetUserId);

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

    const team = db.prepare(`SELECT owner_user_id FROM teams WHERE id = ?`).get(teamId);
    if (!team) {
      return res.status(404).json({ error: 'Team not found' });
    }

    const actorMember = db.prepare(
      `SELECT role FROM team_members WHERE team_id = ? AND user_id = ?`
    ).get(teamId, actorId);
    if (!actorMember || !['owner', 'manager'].includes(actorMember.role)) {
      return res.status(403).json({ error: 'Only owners and managers can remove members' });
    }

    if (actorMember.role === 'manager') {
      const target = db.prepare(
        `SELECT role FROM team_members WHERE team_id = ? AND user_id = ?`
      ).get(teamId, targetUserId);
      if (target && target.role === 'owner') {
        return res.status(403).json({ error: 'Managers cannot remove the owner' });
      }
    }

    const targetMember = db.prepare(
      `SELECT 1 FROM team_members WHERE team_id = ? AND user_id = ?`
    ).get(teamId, targetUserId);
    if (!targetMember) {
      return res.status(404).json({ error: 'User is not a member of this team' });
    }

    db.prepare(`DELETE FROM team_members WHERE team_id = ? AND user_id = ?`).run(teamId, targetUserId);

    return res.json({ message: 'Member removed successfully' });
  } catch (err) {
    console.error('team remove member error:', err);
    return res.status(500).json({ error: 'Failed to remove member' });
  }
});

module.exports = router;
