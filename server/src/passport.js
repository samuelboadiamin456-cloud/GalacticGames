const passport = require('passport');
const SteamStrategy = require('passport-steam').Strategy;
const GoogleStrategy = require('passport-google-oauth20').Strategy;
const XboxLiveStrategy = require('passport-xbox-live').Strategy;

// Steam Strategy
passport.use('steam', new SteamStrategy(
  {
    returnURL: process.env.STEAM_RETURN_URL || 'http://localhost:3000/api/steam/return',
    realm: process.env.STEAM_REALM || 'http://steamcommunity.com',
  },
  (identifier, profile, done) => {
    // profile.provider = 'steam'
    // profile.id = identifier
    // profile._json contains steamid, personaname, profileurl, avatar, avatarfull, avatarmedium
    return done(null, profile);
  }
));

// Google Strategy
passport.use('google', new GoogleStrategy(
  {
    clientID: process.env.GOOGLE_CLIENT_ID || 'your-google-client-id',
    clientSecret: process.env.GOOGLE_CLIENT_SECRET || 'your-google-client-secret',
    callbackURL: process.env.GOOGLE_CALLBACK_URL || 'http://localhost:3000/api/google/return',
  },
  (accessToken, refreshToken, profile, done) => {
    // profile contains id, displayName, name, emails, photos
    return done(null, profile);
  }
));

// Xbox Live Strategy
passport.use('xbox-live', new XboxLiveStrategy(
  {
    clientID: process.env.XBOX_CLIENT_ID || 'your-xbox-client-id',
    clientSecret: process.env.XBOX_CLIENT_SECRET || 'your-xbox-client-secret',
    tenant: 'common',
  },
  (accessToken, refreshToken, profile, done) => {
    // profile contains xuid, gamertag, displayName, email
    return done(null, profile);
  }
));

// Serialize/deserialize user for session
passport.serializeUser((user, done) => {
  done(null, user);
});

passport.deserializeUser((user, done) => {
  // In a real app, you'd look up the user from the DB
  // For now, just pass through
  done(null, user);
});

module.exports = passport;