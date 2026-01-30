const db = require('../config/database');

// Get all voting (Admin)
const getAllVoting = async (req, res) => {
    try {
        const [votings] = await db.query(`
      SELECT v.*, u.name as creator_name,
      (SELECT COUNT(*) FROM votes WHERE voting_id = v.id) as total_votes
      FROM voting v
      LEFT JOIN users u ON v.created_by = u.id
      ORDER BY v.created_at DESC
    `);

        res.json({
            success: true,
            data: votings
        });
    } catch (error) {
        console.error('Get all voting error:', error);
        res.status(500).json({
            success: false,
            message: 'Terjadi kesalahan saat mengambil data voting.'
        });
    }
};

// Get voting available for user (based on category)
const getAvailableVoting = async (req, res) => {
    try {
        const userId = req.user.id;
        const userCategory = req.user.category;

        const [votings] = await db.query(`
      SELECT DISTINCT v.*,
      (SELECT COUNT(*) FROM votes WHERE voting_id = v.id AND user_id = ?) as user_voted,
      (SELECT COUNT(*) FROM votes WHERE voting_id = v.id) as total_votes
      FROM voting v
      INNER JOIN voting_categories vc ON v.id = vc.voting_id
      WHERE vc.category = ?
      ORDER BY v.created_at DESC
    `, [userId, userCategory]);

        res.json({
            success: true,
            data: votings
        });
    } catch (error) {
        console.error('Get available voting error:', error);
        res.status(500).json({
            success: false,
            message: 'Terjadi kesalahan saat mengambil data voting.'
        });
    }
};

// Get voting by ID
const getVotingById = async (req, res) => {
    try {
        const { id } = req.params;
        const userId = req.user.id;

        const [votings] = await db.query(`
      SELECT v.*,
      (SELECT COUNT(*) FROM votes WHERE voting_id = v.id AND user_id = ?) as user_voted,
      (SELECT COUNT(*) FROM votes WHERE voting_id = v.id) as total_votes
      FROM voting v
      WHERE v.id = ?
    `, [userId, id]);

        if (votings.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Voting tidak ditemukan.'
            });
        }

        // Get options
        const [options] = await db.query(
            'SELECT * FROM voting_options WHERE voting_id = ?',
            [id]
        );

        // Get allowed categories
        const [categories] = await db.query(
            'SELECT category FROM voting_categories WHERE voting_id = ?',
            [id]
        );

        res.json({
            success: true,
            data: {
                ...votings[0],
                options,
                allowed_categories: categories.map(c => c.category)
            }
        });
    } catch (error) {
        console.error('Get voting by ID error:', error);
        res.status(500).json({
            success: false,
            message: 'Terjadi kesalahan saat mengambil detail voting.'
        });
    }
};

// Create voting (Admin)
const createVoting = async (req, res) => {
    try {
        const { title, description, start_date, end_date, categories } = req.body;
        const createdBy = req.user.id;

        // Validation
        if (!title) {
            return res.status(400).json({
                success: false,
                message: 'Judul voting wajib diisi.'
            });
        }

        // Insert voting
        const [result] = await db.query(
            'INSERT INTO voting (title, description, start_date, end_date, created_by, status) VALUES (?, ?, ?, ?, ?, ?)',
            [title, description, start_date, end_date, createdBy, 'closed']
        );

        const votingId = result.insertId;

        // Insert categories
        if (categories && categories.length > 0) {
            const categoryValues = categories.map(cat => [votingId, cat]);
            await db.query(
                'INSERT INTO voting_categories (voting_id, category) VALUES ?',
                [categoryValues]
            );
        }

        res.status(201).json({
            success: true,
            message: 'Voting berhasil dibuat.',
            data: { id: votingId }
        });
    } catch (error) {
        console.error('Create voting error:', error);
        res.status(500).json({
            success: false,
            message: 'Terjadi kesalahan saat membuat voting.'
        });
    }
};

// Update voting (Admin)
const updateVoting = async (req, res) => {
    try {
        const { id } = req.params;
        const { title, description, start_date, end_date, categories } = req.body;

        // Update voting
        await db.query(
            'UPDATE voting SET title = ?, description = ?, start_date = ?, end_date = ? WHERE id = ?',
            [title, description, start_date, end_date, id]
        );

        // Update categories
        if (categories) {
            await db.query('DELETE FROM voting_categories WHERE voting_id = ?', [id]);

            if (categories.length > 0) {
                const categoryValues = categories.map(cat => [id, cat]);
                await db.query(
                    'INSERT INTO voting_categories (voting_id, category) VALUES ?',
                    [categoryValues]
                );
            }
        }

        res.json({
            success: true,
            message: 'Voting berhasil diupdate.'
        });
    } catch (error) {
        console.error('Update voting error:', error);
        res.status(500).json({
            success: false,
            message: 'Terjadi kesalahan saat mengupdate voting.'
        });
    }
};

// Delete voting (Admin)
const deleteVoting = async (req, res) => {
    try {
        const { id } = req.params;

        await db.query('DELETE FROM voting WHERE id = ?', [id]);

        res.json({
            success: true,
            message: 'Voting berhasil dihapus.'
        });
    } catch (error) {
        console.error('Delete voting error:', error);
        res.status(500).json({
            success: false,
            message: 'Terjadi kesalahan saat menghapus voting.'
        });
    }
};

// Update voting status (Admin)
const updateVotingStatus = async (req, res) => {
    try {
        const { id } = req.params;
        const { status } = req.body;

        if (!['open', 'closed'].includes(status)) {
            return res.status(400).json({
                success: false,
                message: 'Status tidak valid. Gunakan "open" atau "closed".'
            });
        }

        await db.query('UPDATE voting SET status = ? WHERE id = ?', [status, id]);

        res.json({
            success: true,
            message: `Voting berhasil ${status === 'open' ? 'dibuka' : 'ditutup'}.`
        });
    } catch (error) {
        console.error('Update voting status error:', error);
        res.status(500).json({
            success: false,
            message: 'Terjadi kesalahan saat mengupdate status voting.'
        });
    }
};

// Submit vote (User)
const submitVote = async (req, res) => {
    try {
        const { id } = req.params;
        const { option_id } = req.body;
        const userId = req.user.id;
        const userCategory = req.user.category;

        // Check if voting exists and is open
        const [votings] = await db.query(
            'SELECT * FROM voting WHERE id = ? AND status = ?',
            [id, 'open']
        );

        if (votings.length === 0) {
            return res.status(400).json({
                success: false,
                message: 'Voting tidak tersedia atau sudah ditutup.'
            });
        }

        // Check if user category is allowed
        const [allowedCategories] = await db.query(
            'SELECT * FROM voting_categories WHERE voting_id = ? AND category = ?',
            [id, userCategory]
        );

        if (allowedCategories.length === 0) {
            return res.status(403).json({
                success: false,
                message: 'Anda tidak diizinkan untuk voting ini.'
            });
        }

        // Check if user already voted
        const [existingVotes] = await db.query(
            'SELECT * FROM votes WHERE user_id = ? AND voting_id = ?',
            [userId, id]
        );

        if (existingVotes.length > 0) {
            return res.status(400).json({
                success: false,
                message: 'Anda sudah melakukan voting sebelumnya.'
            });
        }

        // Check if option exists
        const [options] = await db.query(
            'SELECT * FROM voting_options WHERE id = ? AND voting_id = ?',
            [option_id, id]
        );

        if (options.length === 0) {
            return res.status(400).json({
                success: false,
                message: 'Opsi voting tidak valid.'
            });
        }

        // Insert vote
        await db.query(
            'INSERT INTO votes (user_id, voting_id, option_id) VALUES (?, ?, ?)',
            [userId, id, option_id]
        );

        res.status(201).json({
            success: true,
            message: 'Vote berhasil disimpan. Terima kasih!'
        });
    } catch (error) {
        console.error('Submit vote error:', error);
        res.status(500).json({
            success: false,
            message: 'Terjadi kesalahan saat menyimpan vote.'
        });
    }
};

// Get voting results
const getResults = async (req, res) => {
    try {
        const { id } = req.params;

        // Get voting info
        const [votings] = await db.query('SELECT * FROM voting WHERE id = ?', [id]);

        if (votings.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Voting tidak ditemukan.'
            });
        }

        const voting = votings[0];

        // For users, only show results if voting is closed
        if (req.user.role === 'user' && voting.status !== 'closed') {
            return res.status(403).json({
                success: false,
                message: 'Hasil voting hanya dapat dilihat setelah voting ditutup.'
            });
        }

        // Get results
        const [results] = await db.query(`
      SELECT 
        vo.id,
        vo.voting_id,
        vo.option_name,
        vo.image_url,
        COUNT(v.id) as vote_count
      FROM voting_options vo
      LEFT JOIN votes v ON vo.id = v.option_id
      WHERE vo.voting_id = ?
      GROUP BY vo.id, vo.voting_id, vo.option_name, vo.image_url
      ORDER BY vote_count DESC
    `, [id]);

        const totalVotes = results.reduce((sum, r) => sum + r.vote_count, 0);

        res.json({
            success: true,
            data: {
                voting,
                results,
                total_votes: totalVotes
            }
        });
    } catch (error) {
        console.error('Get results error:', error);
        res.status(500).json({
            success: false,
            message: 'Terjadi kesalahan saat mengambil hasil voting.'
        });
    }
};

module.exports = {
    getAllVoting,
    getAvailableVoting,
    getVotingById,
    createVoting,
    updateVoting,
    deleteVoting,
    updateVotingStatus,
    submitVote,
    getResults
};
