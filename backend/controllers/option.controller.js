const db = require('../config/database');

// Get all options for a voting
const getOptions = async (req, res) => {
    try {
        const { votingId } = req.params;

        const [options] = await db.query(
            'SELECT * FROM voting_options WHERE voting_id = ? ORDER BY id ASC',
            [votingId]
        );

        res.json({
            success: true,
            data: options
        });
    } catch (error) {
        console.error('Get options error:', error);
        res.status(500).json({
            success: false,
            message: 'Terjadi kesalahan saat mengambil opsi voting.'
        });
    }
};

// Create option (Admin)
const createOption = async (req, res) => {
    try {
        const { votingId } = req.params;
        const { option_name, image_url } = req.body;

        // Validation
        if (!option_name) {
            return res.status(400).json({
                success: false,
                message: 'Nama opsi wajib diisi.'
            });
        }

        // Check if voting exists
        const [votings] = await db.query('SELECT id FROM voting WHERE id = ?', [votingId]);

        if (votings.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Voting tidak ditemukan.'
            });
        }

        // Insert option
        const [result] = await db.query(
            'INSERT INTO voting_options (voting_id, option_name, image_url) VALUES (?, ?, ?)',
            [votingId, option_name, image_url]
        );

        res.status(201).json({
            success: true,
            message: 'Opsi berhasil ditambahkan.',
            data: { id: result.insertId }
        });
    } catch (error) {
        console.error('Create option error:', error);
        res.status(500).json({
            success: false,
            message: 'Terjadi kesalahan saat menambahkan opsi.'
        });
    }
};

// Upload option with image (Admin)
const uploadOption = async (req, res) => {
    try {
        const { votingId } = req.params;
        const option_name = req.body.option_name || req.body.optionName || null;

        if (!option_name) {
            return res.status(400).json({
                success: false,
                message: 'Nama opsi wajib diisi.'
            });
        }

        // Check if voting exists
        const [votings] = await db.query('SELECT id FROM voting WHERE id = ?', [votingId]);

        if (votings.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Voting tidak ditemukan.'
            });
        }

        if (!req.file) {
            return res.status(400).json({
                success: false,
                message: 'File gambar tidak ditemukan.'
            });
        }

        const imagePath = `/uploads/options/${req.file.filename}`;

        const [result] = await db.query(
            'INSERT INTO voting_options (voting_id, option_name, image_url) VALUES (?, ?, ?)',
            [votingId, option_name, imagePath]
        );

        res.status(201).json({
            success: true,
            message: 'Opsi berhasil ditambahkan dengan gambar.',
            data: { id: result.insertId, image_url: imagePath }
        });
    } catch (error) {
        console.error('Upload option error:', error);
        res.status(500).json({
            success: false,
            message: 'Terjadi kesalahan saat mengupload opsi.'
        });
    }
};

// Update option (Admin)
const updateOption = async (req, res) => {
    try {
        const { id } = req.params;
        const { option_name, image_url } = req.body;

        // Validation
        if (!option_name) {
            return res.status(400).json({
                success: false,
                message: 'Nama opsi wajib diisi.'
            });
        }

        await db.query(
            'UPDATE voting_options SET option_name = ?, image_url = ? WHERE id = ?',
            [option_name, image_url, id]
        );

        res.json({
            success: true,
            message: 'Opsi berhasil diupdate.'
        });
    } catch (error) {
        console.error('Update option error:', error);
        res.status(500).json({
            success: false,
            message: 'Terjadi kesalahan saat mengupdate opsi.'
        });
    }
};

// Delete option (Admin)
const deleteOption = async (req, res) => {
    try {
        const { id } = req.params;

        await db.query('DELETE FROM voting_options WHERE id = ?', [id]);

        res.json({
            success: true,
            message: 'Opsi berhasil dihapus.'
        });
    } catch (error) {
        console.error('Delete option error:', error);
        res.status(500).json({
            success: false,
            message: 'Terjadi kesalahan saat menghapus opsi.'
        });
    }
};

module.exports = {
    getOptions,
    createOption,
    uploadOption,
    updateOption,
    deleteOption
};
