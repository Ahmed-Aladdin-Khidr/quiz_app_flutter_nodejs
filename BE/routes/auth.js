const express = require('express');
const router = express.Router();
const { readJSONFile, writeJSONFile } = require('../utils/fileHelper');

/**
 * POST /api/login
 * Authenticate user and return user_id
 * Body: { user_name: string, user_password: string }
 * Returns: { user_id: string } or { error: string }
 */
router.post('/login', (req, res) => {
  try {
    const { user_name, user_password } = req.body;

    if (!user_name || !user_password) {
      return res.status(400).json({ error: 'user_name and user_password are required' });
    }

    const users = readJSONFile('users.json');
    const user = users.find(
      u => u.user_name === user_name && u.user_password === user_password
    );

    if (!user) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    res.json({ user_id: user.user_id });
  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

/**
 * POST /api/signup
 * Create a new user account
 * Body: { user_name: string, user_password: string }
 * Returns: { success: true, message: string } or { error: string }
 */
router.post('/signup', (req, res) => {
  try {
    const { user_name, user_password } = req.body;

    if (!user_name || !user_password) {
      return res.status(400).json({ error: 'user_name and user_password are required' });
    }

    const users = readJSONFile('users.json');
    
    // Check if username already exists
    const existingUser = users.find(u => u.user_name === user_name);
    if (existingUser) {
      return res.status(409).json({ error: 'Username already exists' });
    }

    // Generate new user_id (max existing ID + 1)
    let newUserId = '1';
    if (users.length > 0) {
      const maxId = Math.max(...users.map(u => parseInt(u.user_id) || 0));
      newUserId = String(maxId + 1);
    }

    // Create new user
    const newUser = {
      user_id: newUserId,
      user_name: user_name,
      user_password: user_password
    };

    // Add to users array and write to file
    users.push(newUser);
    writeJSONFile('users.json', users);

    res.json({ 
      success: true, 
      message: 'User created successfully' 
    });
  } catch (error) {
    console.error('Signup error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

module.exports = router;
