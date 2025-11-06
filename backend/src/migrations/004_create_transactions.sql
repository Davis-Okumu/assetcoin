-- =========================
-- 4. Transactions Table (Ledger)
-- =========================
CREATE TABLE IF NOT EXISTS `transactions` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tokenId` INT UNSIGNED NOT NULL,
  `fromUserId` INT UNSIGNED DEFAULT NULL,
  `toUserId` INT UNSIGNED NOT NULL,
  `amount` INT UNSIGNED NOT NULL,
  `timestamp` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `txHash` CHAR(64) NOT NULL,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`tokenId`) REFERENCES `tokens`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`fromUserId`) REFERENCES `users`(`id`) ON DELETE SET NULL,
  FOREIGN KEY (`toUserId`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;