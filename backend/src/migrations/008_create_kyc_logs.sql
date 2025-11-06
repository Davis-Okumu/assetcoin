-- =========================
-- 7. KYC LOGS Table
-- =========================
CREATE TABLE IF NOT EXISTS `kyc_logs` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `userId` INT UNSIGNED NOT NULL,
  `submittedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `verifiedAt` DATETIME DEFAULT NULL,
  `status` ENUM('pending','approved','rejected') DEFAULT 'pending',
  `remarks` TEXT DEFAULT NULL,
  `idDocumentUrl` VARCHAR(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`userId`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;