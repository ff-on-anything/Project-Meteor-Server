-- The job (soul crystal) a character had on at logout, for databases created before
-- characters_parametersave.currentJob. Re-runnable.
ALTER TABLE `characters_parametersave` ADD COLUMN IF NOT EXISTS `currentJob` tinyint(3) unsigned NOT NULL DEFAULT 0 AFTER `mainSkillLevel`;
