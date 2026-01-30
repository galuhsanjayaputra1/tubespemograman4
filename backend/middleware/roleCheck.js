const roleCheck = (allowedRoles) => {
    return (req, res, next) => {
        try {
            // Check if user data exists (from auth middleware)
            if (!req.user) {
                return res.status(401).json({
                    success: false,
                    message: 'Unauthorized. Silakan login terlebih dahulu.'
                });
            }

            // Check if user role is allowed
            if (!allowedRoles.includes(req.user.role)) {
                return res.status(403).json({
                    success: false,
                    message: `Akses ditolak. Fitur ini hanya untuk ${allowedRoles.join(' atau ')}.`
                });
            }

            next();
        } catch (error) {
            return res.status(500).json({
                success: false,
                message: 'Terjadi kesalahan saat memeriksa role.'
            });
        }
    };
};

module.exports = roleCheck;
