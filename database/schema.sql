CREATE DATABASE IF NOT EXISTS memora_db
    DEFAULT CHARACTER SET utf8mb4
    COLLATE utf8mb4_general_ci;

USE memora_db;

CREATE TABLE IF NOT EXISTS patients (
    id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id VARCHAR(100) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    sex ENUM('M', 'F') NOT NULL,
    birth_year INT,
    birth_month TINYINT,
    birth_day TINYINT,
    height_cm INT,
    weight_kg INT,
    icv FLOAT,
    apoe4 INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS mri_exams (
    id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id VARCHAR(100) NOT NULL,
    exam_datetime DATETIME NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_exams_patient (patient_id),
    CONSTRAINT fk_exams_patient
        FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS mri_results (
    id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id VARCHAR(100) NOT NULL,
    label VARCHAR(10) NOT NULL,
    prob_cn FLOAT,
    prob_ad FLOAT,
    left_hipp_vol FLOAT,
    right_hipp_vol FLOAT,
    total_hipp_vol FLOAT,
    total_hipp_vol_zscore FLOAT,
    left_hipp_vol_zscore FLOAT,
    right_hipp_vol_zscore FLOAT,
    icv FLOAT,
    age INT,
    sex VARCHAR(10),
    apoe4 INT,
    filename VARCHAR(255),
    exam_id INT,
    mask_size_bytes BIGINT,
    mask_md5 VARCHAR(64),
    mask_sha256 VARCHAR(128),
    mask_voxel_count INT,
    mask_dims VARCHAR(64),
    pred_filepath VARCHAR(255),
    pred_resampled TINYINT DEFAULT 0,
    detailed_opinion TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_results_patient (patient_id),
    INDEX idx_results_exam (exam_id),
    CONSTRAINT fk_results_patient
        FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_results_exam
        FOREIGN KEY (exam_id) REFERENCES mri_exams(id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
