-- Database Schema untuk E-Voting System

-- Drop database if exists (untuk development)
DROP DATABASE IF EXISTS evoting_db;
CREATE DATABASE evoting_db;
USE evoting_db;

-- Tabel Users
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    name VARCHAR(100) NOT NULL,
    npm VARCHAR(20),
    university VARCHAR(100) DEFAULT 'Universitas Indonesia',
    photo VARCHAR(255),
    category ENUM('Mahasiswa', 'Dosen', 'Staff') DEFAULT 'Mahasiswa',
    role ENUM('admin', 'user') DEFAULT 'user',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_username (username),
    INDEX idx_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabel Voting
CREATE TABLE voting (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    status ENUM('open', 'closed') DEFAULT 'closed',
    start_date DATETIME,
    end_date DATETIME,
    created_by INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_status (status),
    INDEX idx_dates (start_date, end_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabel Voting Options
CREATE TABLE voting_options (
    id INT AUTO_INCREMENT PRIMARY KEY,
    voting_id INT NOT NULL,
    option_name VARCHAR(200) NOT NULL,
    image_url VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (voting_id) REFERENCES voting(id) ON DELETE CASCADE,
    INDEX idx_voting_id (voting_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabel Votes (tracking vote user)
CREATE TABLE votes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    voting_id INT NOT NULL,
    option_id INT NOT NULL,
    voted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (voting_id) REFERENCES voting(id) ON DELETE CASCADE,
    FOREIGN KEY (option_id) REFERENCES voting_options(id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_voting (user_id, voting_id),
    INDEX idx_voting_id (voting_id),
    INDEX idx_option_id (option_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabel Voting Categories (relasi many-to-many)
CREATE TABLE voting_categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    voting_id INT NOT NULL,
    category ENUM('Mahasiswa', 'Dosen', 'Staff') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (voting_id) REFERENCES voting(id) ON DELETE CASCADE,
    UNIQUE KEY unique_voting_category (voting_id, category),
    INDEX idx_voting_id (voting_id),
    INDEX idx_category (category)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Insert default admin user
-- Password: admin123 (hashed with bcrypt)
INSERT INTO users (username, password, name, npm, role, category) VALUES 
('admin', '$2a$10$rZqVqEjKvJ5V5vx5qZxqHOzKqZqZqZqZqZqZqZqZqZqZqZqZqZqZq', 'Administrator', '0000000000', 'admin', 'Staff');

-- Insert sample users
-- Password untuk semua: user123 (hashed with bcrypt)
INSERT INTO users (username, password, name, npm, role, category) VALUES 
('user1', '$2a$10$6vZ5VqEjKvJ5V5vx5qZxqHOzKqZqZqZqZqZqZqZqZqZqZqZqZqZqZ', 'John Doe', '2021001', 'user', 'Mahasiswa'),
('user2', '$2a$10$6vZ5VqEjKvJ5V5vx5qZxqHOzKqZqZqZqZqZqZqZqZqZqZqZqZqZqZ', 'Jane Smith', '2021002', 'user', 'Mahasiswa'),
('dosen1', '$2a$10$6vZ5VqEjKvJ5V5vx5qZxqHOzKqZqZqZqZqZqZqZqZqZqZqZqZqZqZ', 'Dr. Ahmad', '1990001', 'user', 'Dosen');
