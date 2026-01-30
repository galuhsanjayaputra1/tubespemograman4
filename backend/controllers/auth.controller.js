const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const db = require('../config/database');
require('dotenv').config();

// Register new user
const register = async (req, res) => {
    try {
        const { username, password, name, npm, category, university } = req.body;

        // Validation
        if (!username || !password || !name) {
            return res.status(400).json({
                success: false,
                message: 'Username, password, dan nama wajib diisi.'
            });
        }

        if (password.length < 6) {
            return res.status(400).json({
                success: false,
                message: 'Password minimal 6 karakter.'
            });
        }

        // Check if username already exists
        const [existingUsers] = await db.query(
            'SELECT id FROM users WHERE username = ?',
            [username]
        );

        if (existingUsers.length > 0) {
            return res.status(400).json({
                success: false,
                message: 'Username sudah digunakan.'
            });
        }

        // Hash password
        const hashedPassword = await bcrypt.hash(password, 10);

        // Insert new user - build columns dynamically to support different DB schemas
        const columns = ['username', 'password', 'name', 'npm', 'category', 'role'];
        const placeholders = ['?', '?', '?', '?', '?', '?'];
        const values = [username, hashedPassword, name, npm || null, category || 'Mahasiswa', 'user'];

        // If 'university' column exists, include it
        try {
            const [cols] = await db.query("SHOW COLUMNS FROM users LIKE 'university'");
            if (cols && cols.length > 0) {
                // insert 'university' before 'category' to match previous ordering
                const idx = columns.indexOf('category');
                columns.splice(idx, 0, 'university');
                placeholders.splice(idx, 0, '?');
                values.splice(idx, 0, university || 'Universitas Indonesia');
            }
        } catch (err) {
            console.warn('Could not check user columns:', err.message || err);
        }

        const sql = `INSERT INTO users (${columns.join(', ')}) VALUES (${placeholders.join(', ')})`;
        const [result] = await db.query(sql, values);

        res.status(201).json({
            success: true,
            message: 'Registrasi berhasil. Silakan login.',
            data: {
                id: result.insertId,
                username,
                name
            }
        });
    } catch (error) {
        console.error('Register error:', error);
        res.status(500).json({
            success: false,
            message: 'Terjadi kesalahan saat registrasi.'
        });
    }
};

// Login
const login = async (req, res) => {
    try {
        const { username, password } = req.body;

        console.log('=== LOGIN ATTEMPT ===');
        console.log('Username:', username);
        console.log('Request headers:', JSON.stringify(req.headers));
        console.log('Request body:', JSON.stringify(req.body));

        // If this request did not contain JSON body, inform caller
        if (!req.body || Object.keys(req.body).length === 0) {
            console.warn('Login request received with empty body');
        }

        // Validation
        if (!username || !password) {
            return res.status(400).json({
                success: false,
                message: 'Username dan password wajib diisi.'
            });
        }

        // Find user
        const [users] = await db.query(
            'SELECT * FROM users WHERE username = ?',
            [username]
        );

        console.log('Users found:', users.length);

        if (users.length === 0) {
            console.log('User not found');
            return res.status(401).json({
                success: false,
                message: 'Username atau password salah.'
            });
        }

        const user = users[0];
        console.log('User found:', user.username, 'Role:', user.role);

        // Verify password
        const isPasswordValid = await bcrypt.compare(password, user.password);
        console.log('Password valid:', isPasswordValid);

        if (!isPasswordValid) {
            console.log('Invalid password');
            return res.status(401).json({
                success: false,
                message: 'Username atau password salah.'
            });
        }

        // Generate JWT token
        const token = jwt.sign(
            {
                id: user.id,
                username: user.username,
                role: user.role,
                category: user.category
            },
            process.env.JWT_SECRET,
            { expiresIn: process.env.JWT_EXPIRES_IN || '24h' }
        );

        console.log('Login successful');

        res.json({
            success: true,
            message: 'Login berhasil.',
            data: {
                token,
                user: {
                    id: user.id,
                    username: user.username,
                    name: user.name,
                    npm: user.npm,
                    university: user.university,
                    photo: user.photo,
                    category: user.category,
                    role: user.role
                }
            }
        });
    } catch (error) {
        console.error('Login error:', error);
        res.status(500).json({
            success: false,
            message: 'Terjadi kesalahan saat login.'
        });
    }
};

const getProfile = async (req, res) => {
    try {
        const [users] = await db.query(
            'SELECT id, username, name, npm, university, photo, category, role, created_at FROM users WHERE id = ?',
            [req.user.id]
        );

        if (users.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'User tidak ditemukan.'
            });
        }

        res.json({
            success: true,
            data: users[0]
        });
    } catch (error) {
        console.error('Get profile error:', error);
        res.status(500).json({
            success: false,
            message: 'Terjadi kesalahan saat mengambil profil.'
        });
    }
};

// Update profile
const updateProfile = async (req, res) => {
    try {
        console.log('=== UPDATE PROFILE REQUEST ===');
        console.log('User ID:', req.user.id);
        console.log('Request Body:', req.body);
        console.log('Request File:', req.file ? req.file.filename : 'No file');

        const userId = req.user.id;
        const { name, npm, university } = req.body;

        // Build update query dynamically
        let updateFields = [];
        let updateValues = [];

        if (name) {
            console.log('Adding name to update:', name);
            updateFields.push('name = ?');
            updateValues.push(name);
        }

        if (npm !== undefined && npm !== null) {
            console.log('Adding npm to update:', npm);
            updateFields.push('npm = ?');
            updateValues.push(npm);
        }

        if (university) {
            console.log('Adding university to update:', university);
            updateFields.push('university = ?');
            updateValues.push(university);
        }

        // Handle photo upload if present
        if (req.file) {
            const fs = require('fs');
            // Robustly determine saved file path (multer sets .path for diskStorage; fallback to destination + filename)
            let filePathOnDisk = req.file.path;
            if (!filePathOnDisk && req.file.destination && req.file.filename) {
                const path = require('path');
                filePathOnDisk = path.join(req.file.destination, req.file.filename);
            }

            if (!filePathOnDisk) {
                console.error('Cannot determine uploaded file path:', req.file);
                return res.status(500).json({ success: false, message: 'Gagal memproses file yang diupload.' });
            }

            console.log('Uploaded file saved as:', filePathOnDisk);

            try {
                // Validate file content by checking magic bytes (JPEG, PNG, GIF, WEBP)
                const fd = fs.openSync(filePathOnDisk, 'r');
                const header = Buffer.alloc(12);
                fs.readSync(fd, header, 0, 12, 0);
                fs.closeSync(fd);

                const isImage = (buf) => {
                    // JPEG: FF D8
                    if (buf[0] === 0xFF && buf[1] === 0xD8) return true;
                    // PNG: 89 50 4E 47
                    if (buf[0] === 0x89 && buf[1] === 0x50 && buf[2] === 0x4E && buf[3] === 0x47) return true;
                    // GIF: 'GIF87a' or 'GIF89a'
                    if (buf.slice(0, 3).toString() === 'GIF') return true;
                    // WEBP: 'RIFF' .... 'WEBP'
                    if (buf.slice(0, 4).toString() === 'RIFF' && buf.slice(8, 12).toString() === 'WEBP') return true;
                    return false;
                };

                if (!isImage(header)) {
                    // Not an image -> remove uploaded file and return error
                    console.warn('Uploaded file is not an image, deleting:', filePathOnDisk);
                    try { fs.unlinkSync(filePathOnDisk); } catch (e) { console.warn('Failed to delete invalid upload:', e); }

                    return res.status(400).json({ success: false, message: 'Only image files are allowed (jpeg, jpg, png, gif, webp)'});
                }

                // Passed validation -> keep file and save its public path
                const photoPath = `/uploads/profiles/${req.file.filename}`;
                console.log('Adding photo to update:', photoPath);
                updateFields.push('photo = ?');
                updateValues.push(photoPath);

                // Delete old photo if exists
                const [existingUser] = await db.query('SELECT photo FROM users WHERE id = ?', [userId]);
                if (existingUser[0].photo) {
                    const oldPhotoPath = '.' + existingUser[0].photo;
                    if (fs.existsSync(oldPhotoPath)) {
                        console.log('Deleting old photo:', oldPhotoPath);
                        fs.unlinkSync(oldPhotoPath);
                    }
                }
            } catch (err) {
                console.error('Error validating uploaded file:', err);
                // Attempt to remove file if exists
                try { fs.unlinkSync(filePathOnDisk); } catch (e) { console.warn('Failed to delete after validation error:', e); }
                return res.status(400).json({ success: false, message: 'Gagal memproses file yang diupload. Pastikan file gambar yang valid.' });
            }
        }

        if (updateFields.length === 0) {
            console.log('No fields to update');
            return res.status(400).json({
                success: false,
                message: 'Tidak ada data yang diupdate.'
            });
        }

        updateValues.push(userId);
        const updateQuery = `UPDATE users SET ${updateFields.join(', ')} WHERE id = ?`;

        console.log('Update Query:', updateQuery);
        console.log('Update Values:', updateValues);

        await db.query(updateQuery, updateValues);
        console.log('Profile updated successfully');

        // Get updated user data
        const [updatedUser] = await db.query(
            'SELECT id, username, name, npm, university, photo, category, role FROM users WHERE id = ?',
            [userId]
        );

        console.log('Updated User Data:', updatedUser[0]);

        res.json({
            success: true,
            message: 'Profil berhasil diupdate.',
            data: updatedUser[0]
        });
    } catch (error) {
        console.error('Update profile error:', error);
        res.status(500).json({
            success: false,
            message: 'Terjadi kesalahan saat mengupdate profil.'
        });
    }
};

module.exports = {
    register,
    login,
    getProfile,
    updateProfile
};
