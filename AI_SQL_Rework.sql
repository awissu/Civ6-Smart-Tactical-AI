-- ===========================================================================
-- 1. ОБЩИЕ ГЛОБАЛЬНЫЕ НАСТРОЙКИ ИИ (Реальные таблицы и заводские масштабы)
-- ===========================================================================

-- 1.1 КОНТРОЛЬ ЛОЯЛЬНОСТИ
UPDATE GlobalParameters SET Value = 20 WHERE Name = 'LOYALTY_PER_TURN_FROM_NEARBY_CITIZEN_PRESSURE_MAX_LOYALTY';

-- 1.2 БАЗОВЫЙ БОЕВОЙ ПРИОРИТЕТ И УМЕРЕННАЯ АВИАЦИЯ ДЛЯ ВСЕХ НАЦИЙ (База: 3.0 и 1.0)
UPDATE PseudoYields SET DefaultValue = 2.8  WHERE PseudoYieldType = 'PSEUDOYIELD_UNIT_AIR_COMBAT';    
UPDATE PseudoYields SET DefaultValue = 1.38 WHERE PseudoYieldType = 'PSEUDOYIELD_UNIT_COMBAT';  

-- 1.2.1 Учёт зоны контроля (ZoC) при построении линии фронта и обходах (база 0.1)
UPDATE GlobalParameters SET Value = 0.35 WHERE Name = 'AI_ZONE_OF_CONTROL_DISCOUNT';      

-- 1.2.2 Поднимаем базовую привлекательность клеток со стратегическими ресурсами 
-- (база: 0, роскошь (LUXURY_RESOURCE_FERTILITY) 5, бонусный (BONUS_RESOURCE_FERTILITY) 0)
UPDATE GlobalParameters SET Value = 2 WHERE Name = 'STRATEGIC_RESOURCE_FERTILITY';

-- 1.3 РЕЛИГИОЗНЫЙ РЕБАЛАНС ДЛЯ УМЕНЬШЕНИЯ СПАМА ВЕРОЙ (База: 0.5)
UPDATE PseudoYields SET DefaultValue = 0.3 WHERE PseudoYieldType = 'PSEUDOYIELD_GPP_PROPHET';

-- 1.4 СБАЛАНСИРОВАННОЕ ДОВОЛЬСТВО, ТУРИЗМ, РЕЛИКВИИ И ДИПЛОМАТИЯ (База: 1.0, 1.0, 10.0, 0.25)
UPDATE PseudoYields SET DefaultValue = 1.3  WHERE PseudoYieldType = 'PSEUDOYIELD_HAPPINESS';
UPDATE PseudoYields SET DefaultValue = 1.3  WHERE PseudoYieldType = 'PSEUDOYIELD_TOURISM';
UPDATE PseudoYields SET DefaultValue = 12.0 WHERE PseudoYieldType = 'PSEUDOYIELD_GREATWORK_RELIC';
UPDATE PseudoYields SET DefaultValue = 0.15 WHERE PseudoYieldType = 'PSEUDOYIELD_DIPLOMATIC_BONUS';

-- 1.5 УСКОРЕНИЕ ЗАКЛАДКИ БАЗОВЫХ РАЙОНОВ (Откалибровано на 2.2 вместо 3.5, чтобы районы не вытесняли юниты и ПВО)
UPDATE PseudoYields SET DefaultValue = 2.2 WHERE PseudoYieldType = 'PSEUDOYIELD_DISTRICT';

-- 1.6 ГЛОБАЛЬНЫЕ ПАРАМЕТРЫ ДИПЛОМАТИИ (пауза в ходах между торговыми предложениями ИИ)
UPDATE GlobalParameters SET Value = 15 WHERE Name = 'AI_TURNS_BETWEEN_TRADES';

-- 1.7 СТРОИТЕЛИ: умеренный старт, чтобы не строить лишние улучшения при 1-3 жителях (снижено до 2.0, чтобы не перебивать юниты)
UPDATE PseudoYields SET DefaultValue = 2.0 WHERE PseudoYieldType = 'PSEUDOYIELD_IMPROVEMENT';
UPDATE TreeData     SET DefaultData  = '6' WHERE TreeName = 'Build City Improvement' AND Tag = 'Improvement Builder Contract';

-- 1.8 БАЗОВЫЙ ПРИОРИТЕТ ЗАЧИСТКИ ВАРВАРОВ С 1-ГО ХОДА (База: 0.5)
UPDATE PseudoYields SET DefaultValue = 1.5 WHERE PseudoYieldType = 'PSEUDOYIELD_CLEAR_BANDIT_CAMPS';

-- 1.9 БАЗОВЫЙ ПРИОРИТЕТ ТОРГОВЫХ ПУТЕЙ (База: 1.0)
UPDATE PseudoYields SET DefaultValue = 1.8 WHERE PseudoYieldType = 'PSEUDOYIELD_UNIT_TRADE';

-- ===========================================================================
-- 2. РЕГИСТРАЦИЯ ЧИСТЫХ ОДНОСИСТЕМНЫХ СПИСКОВ
-- ===========================================================================
-- Создаём стратегии Атомной и Информационной эпох один раз в основном файле (в ванили их нет)
INSERT OR IGNORE INTO Strategies (StrategyType, NumConditionsNeeded) VALUES 
('STRATEGY_ATOMIC_CHANGES',      1),
('STRATEGY_INFORMATION_CHANGES', 1);

INSERT OR IGNORE INTO StrategyConditions (StrategyType, ConditionFunction, ThresholdValue, Forbidden, Disqualifier, Exclusive) VALUES 
('STRATEGY_ATOMIC_CHANGES',      'Is Atomic',      0, 0, 0, 0),
('STRATEGY_ATOMIC_CHANGES',      'Is Not Major',   0, 0, 1, 0),
('STRATEGY_INFORMATION_CHANGES', 'Is Information', 0, 0, 0, 0),
('STRATEGY_INFORMATION_CHANGES', 'Is Not Major',   0, 0, 1, 0);

-- Регистрация классовых списков для научной, культурной и религиозной побед
INSERT OR IGNORE INTO AiListTypes (ListType) VALUES 
('ScientificClasses'), ('CulturalClasses'), ('ReligiousClasses'), ('CulturalPseudoYields');

INSERT OR IGNORE INTO AiLists (ListType, System) VALUES 
('ScientificClasses',    'UnitPromotionClasses'),
('CulturalClasses',      'UnitPromotionClasses'),
('ReligiousClasses',     'UnitPromotionClasses'),
('CulturalPseudoYields', 'PseudoYields');

INSERT OR IGNORE INTO Strategy_Priorities (StrategyType, ListType) VALUES 
('VICTORY_STRATEGY_SCIENCE_VICTORY',   'ScientificClasses'),
('VICTORY_STRATEGY_CULTURAL_VICTORY',  'CulturalClasses'),
('VICTORY_STRATEGY_CULTURAL_VICTORY',  'CulturalPseudoYields'),
('VICTORY_STRATEGY_RELIGIOUS_VICTORY', 'ReligiousClasses');

-- Односистемные списки (только реально используемые в файле)
INSERT OR IGNORE INTO AiListTypes (ListType) VALUES 
('DefaultMilitaryTactics'), ('ScientificInfrastructure'), ('CulturalInfrastructure'),
('MedievalPseudoYields'), ('RenaissancePseudoYields'),
('IndustrialPseudoYields'), ('ModernPseudoYields'), ('AtomicPseudoYields'), ('InformationPseudoYields'),
('ReligiousVictoryPseudoYields'), ('ReligiousVictoryYields'),
('MilitaryVictoryPseudoYields'), ('StandardSettlePlot'),
('DefaultMilitaryUnits'), ('DefaultMilitaryDistricts'), ('DefaultMilitaryProjects'),
('DefaultMilitaryOpTypes'),
('MilitaryVictoryDistricts'), ('MilitaryVictoryProjects'), ('MilitaryVictoryTactics'), ('MilitaryVictoryDiplomatic'), ('MilitaryVictorySettle'),
('MilitaryVictoryClasses'), ('MilitaryVictorySavings'),
('ScientificUnits'), ('ScientificProjects'), ('ScientificTactics'), ('ScientificOpTypes'),
('CulturalUnits'), ('CulturalProjects'), ('CulturalTactics'), ('CulturalOpTypes'),
('ReligiousUnits'), ('ReligiousDistricts'), ('ReligiousProjects'), ('ReligiousTactics'), ('ReligiousOpTypes'),
('MedievalUnits'), ('RenaissanceUnits'), ('AtomicUnits'), ('InformationUnits'),
('StrategyRapidMobilization'),
('RSTDefenseUnitBuilds'), ('RSTDefensePseudoYields'), ('RSTCatchingPseudoYields'), ('RSTEnoughPseudoYields');

-- Базовые списки привязываем напрямую к TRAIT_LEADER_MAJOR_CIV (основные державы)
INSERT OR IGNORE INTO AiLists (ListType, LeaderType, System) VALUES 
('DefaultMilitaryTactics',    'TRAIT_LEADER_MAJOR_CIV', 'Tactics'),
('DefaultMilitaryUnits',      'TRAIT_LEADER_MAJOR_CIV', 'Units'),
('DefaultMilitaryOpTypes',    'TRAIT_LEADER_MAJOR_CIV', 'AiOperationTypes'),
('DefaultMilitaryDistricts',  'TRAIT_LEADER_MAJOR_CIV', 'Districts'),
('DefaultMilitaryProjects',   'TRAIT_LEADER_MAJOR_CIV', 'Projects'),
('StrategyRapidMobilization', 'TRAIT_LEADER_MAJOR_CIV', 'Units');

-- Остальные списки побед и эпох регистрируем для Strategy_Priorities
-- ДОБАВЛЕНО: вставка через SELECT + WHERE NOT EXISTS, так как в SQLite при LeaderType = NULL
-- обычный INSERT OR IGNORE не распознаёт дубликат (NULL != NULL) и создаёт повторные строки в AiLists
INSERT INTO AiLists (ListType, System)
SELECT v.ListType, v.System
FROM (
    -- Ванильные списки без записи в AiLists
    SELECT 'AtomicPseudoYields'        AS ListType, 'PseudoYields'         AS System UNION ALL
    SELECT 'InformationPseudoYields',               'PseudoYields'                   UNION ALL
    SELECT 'CulturalInfrastructure',                'Districts'                      UNION ALL
    SELECT 'ScientificInfrastructure',              'Districts'                      UNION ALL

    -- Юниты (System = Units)
    SELECT 'ScientificUnits',                       'Units'                          UNION ALL
    SELECT 'CulturalUnits',                         'Units'                          UNION ALL
    SELECT 'ReligiousUnits',                        'Units'                          UNION ALL
    SELECT 'MedievalUnits',                         'Units'                          UNION ALL
    SELECT 'RenaissanceUnits',                      'Units'                          UNION ALL
    SELECT 'AtomicUnits',                           'Units'                          UNION ALL
    SELECT 'InformationUnits',                      'Units'                          UNION ALL

    -- Лимиты одновременных операций (System = AiOperationTypes)
    SELECT 'ScientificOpTypes',                     'AiOperationTypes'               UNION ALL
    SELECT 'CulturalOpTypes',                       'AiOperationTypes'               UNION ALL
    SELECT 'ReligiousOpTypes',                      'AiOperationTypes'               UNION ALL

    -- Классы юнитов (System = UnitPromotionClasses)
    SELECT 'MilitaryVictoryClasses',                'UnitPromotionClasses'           UNION ALL

    -- Районы (System = Districts)
    SELECT 'MilitaryVictoryDistricts',              'Districts'                      UNION ALL
    SELECT 'ReligiousDistricts',                    'Districts'                      UNION ALL

    -- Проекты (System = Projects)
    SELECT 'MilitaryVictoryProjects',               'Projects'                       UNION ALL
    SELECT 'ScientificProjects',                    'Projects'                       UNION ALL
    SELECT 'CulturalProjects',                      'Projects'                       UNION ALL
    SELECT 'ReligiousProjects',                     'Projects'                       UNION ALL

    -- Тактика (System = Tactics)
    SELECT 'MilitaryVictoryTactics',                'Tactics'                        UNION ALL
    SELECT 'ScientificTactics',                     'Tactics'                        UNION ALL
    SELECT 'CulturalTactics',                       'Tactics'                        UNION ALL
    SELECT 'ReligiousTactics',                      'Tactics'                        UNION ALL

    -- Деревья триггеров, дипломатия, расселение и сбережения
    SELECT 'MilitaryVictoryDiplomatic',             'DiplomaticActions'              UNION ALL
    SELECT 'MilitaryVictorySettle',                 'PlotEvaluations'                UNION ALL
    SELECT 'MilitaryVictorySavings',                'SavingTypes'                    UNION ALL

    -- Совместимость с Real Strategy
    SELECT 'RSTDefenseUnitBuilds',                  'UnitPromotionClasses'           UNION ALL
    SELECT 'RSTDefensePseudoYields',                'PseudoYields'                   UNION ALL
    SELECT 'RSTCatchingPseudoYields',               'PseudoYields'                   UNION ALL
    SELECT 'RSTEnoughPseudoYields',                 'PseudoYields'
) v
WHERE NOT EXISTS (
    SELECT 1 FROM AiLists a WHERE a.ListType = v.ListType AND a.LeaderType IS NULL
);

-- Привязка списков к стратегиям (Strategy_Priorities)
INSERT OR IGNORE INTO Strategy_Priorities (StrategyType, ListType) VALUES 
-- Привязка списков эпох
('STRATEGY_MEDIEVAL_CHANGES',          'MedievalUnits'),
('STRATEGY_RENAISSANCE_CHANGES',       'RenaissanceUnits'),
('STRATEGY_ATOMIC_CHANGES',            'AtomicPseudoYields'),
('STRATEGY_ATOMIC_CHANGES',            'AtomicUnits'),
('STRATEGY_INFORMATION_CHANGES',       'InformationPseudoYields'),
('STRATEGY_INFORMATION_CHANGES',       'InformationUnits'),

-- Привязка ванильных списков инфраструктуры к стратегиям победы
('VICTORY_STRATEGY_SCIENCE_VICTORY',   'ScientificInfrastructure'),
('VICTORY_STRATEGY_CULTURAL_VICTORY',  'CulturalInfrastructure'),

-- Остальные списки побед
('VICTORY_STRATEGY_MILITARY_VICTORY',  'MilitaryVictoryDistricts'),
('VICTORY_STRATEGY_MILITARY_VICTORY',  'MilitaryVictoryProjects'),
('VICTORY_STRATEGY_MILITARY_VICTORY',  'MilitaryVictoryTactics'),
('VICTORY_STRATEGY_MILITARY_VICTORY',  'MilitaryVictoryDiplomatic'),
('VICTORY_STRATEGY_MILITARY_VICTORY',  'MilitaryVictorySettle'),
('VICTORY_STRATEGY_MILITARY_VICTORY',  'MilitaryVictoryClasses'),
('VICTORY_STRATEGY_MILITARY_VICTORY',  'MilitaryVictorySavings'),
('VICTORY_STRATEGY_SCIENCE_VICTORY',   'ScientificUnits'),
('VICTORY_STRATEGY_SCIENCE_VICTORY',   'ScientificProjects'),
('VICTORY_STRATEGY_SCIENCE_VICTORY',   'ScientificTactics'),
('VICTORY_STRATEGY_SCIENCE_VICTORY',   'ScientificOpTypes'),
('VICTORY_STRATEGY_CULTURAL_VICTORY',  'CulturalUnits'),
('VICTORY_STRATEGY_CULTURAL_VICTORY',  'CulturalProjects'),
('VICTORY_STRATEGY_CULTURAL_VICTORY',  'CulturalTactics'),
('VICTORY_STRATEGY_CULTURAL_VICTORY',  'CulturalOpTypes'),
('VICTORY_STRATEGY_RELIGIOUS_VICTORY', 'ReligiousUnits'),
('VICTORY_STRATEGY_RELIGIOUS_VICTORY', 'ReligiousDistricts'),
('VICTORY_STRATEGY_RELIGIOUS_VICTORY', 'ReligiousProjects'),
('VICTORY_STRATEGY_RELIGIOUS_VICTORY', 'ReligiousTactics'),
('VICTORY_STRATEGY_RELIGIOUS_VICTORY', 'ReligiousOpTypes');

-- Регистрируем список технологий завоевателя:
-- ДОБАВЛЕНО: защита WHERE NOT EXISTS на случай повторного подключения списка технологий
INSERT OR IGNORE INTO AiListTypes (ListType) VALUES ('MilitaryVictoryTechs');
INSERT INTO AiLists (ListType, System)
SELECT 'MilitaryVictoryTechs', 'Technologies'
WHERE NOT EXISTS (
    SELECT 1 FROM AiLists WHERE ListType = 'MilitaryVictoryTechs' AND LeaderType IS NULL
);
INSERT OR IGNORE INTO Strategy_Priorities (StrategyType, ListType) VALUES 
('VICTORY_STRATEGY_MILITARY_VICTORY', 'MilitaryVictoryTechs');

-- ===========================================================================
-- 3.0 ФИНАНСОВАЯ ДИСЦИПЛИНА И КОНТРОЛЬ КАЗНЫ
-- ===========================================================================
-- Усиливаем базовую ценность золота и резервный фонд в казне на содержание армии
-- SAVING_SLUSH_FUND: неприкосновенный запас (по умолчанию 3), YIELD_GOLD по умолчанию 20
UPDATE AiFavoredItems SET Value = 35 WHERE ListType = 'DefaultYieldBias' AND Item = 'YIELD_GOLD';
UPDATE AiFavoredItems SET Value = 4  WHERE ListType = 'DefaultSavings'   AND Item = 'SAVING_SLUSH_FUND';

-- Экстренная реакция на падение дохода золота по эпохам
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES 
('ClassicalSensitivity', 'YIELD_GOLD', 15), -- Античность: разворот в торговлю при просадке казны
('MedievalSensitivity',  'YIELD_GOLD', 15), -- Средневековье: защита от дефицита при росте армии
('ModernSensitivity',    'YIELD_GOLD', 10); -- Новейшее время: контроль бюджета на дорогую технику

-- ===========================================================================
-- 3.1 МЯГКИЙ ТОРМОЗ РАССЕЛЕНИЯ (Останавливает только суицидальные города)
-- ===========================================================================
DELETE FROM AiFavoredItems WHERE ListType = 'StandardSettlePlot' AND Item = 'Cultural Pressure';
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
('StandardSettlePlot', 'Cultural Pressure', 0,   8);

-- ===========================================================================
-- 3.1.1 ПРИОРИТЕТ СТРАТЕГИЧЕСКИХ РЕСУРСОВ (РАССЕЛЕНИЕ, ГРАНИЦЫ И ДОБЫЧА)
-- ===========================================================================
-- 3.1.1.1 Усиливаем общий вес стратегических ресурсов при выборе места под город (база 2)
UPDATE AiFavoredItems SET Value = 4 WHERE ListType = 'StandardSettlePlot' AND Item = 'Resource Class' AND StringVal = 'RESOURCECLASS_STRATEGIC';

-- 3.1.1.2 Добавляем забытые разработчиками ресурсы поздних эпох в StandardSettlePlot (по аналогии с железом/селитрой)
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Favored, Value, StringVal) VALUES 
('StandardSettlePlot', 'Specific Resource', 0, 6,  'RESOURCE_COAL'),
('StandardSettlePlot', 'Specific Resource', 0, 8,  'RESOURCE_OIL'),
('StandardSettlePlot', 'Specific Resource', 0, 8,  'RESOURCE_ALUMINUM'),
('StandardSettlePlot', 'Specific Resource', 0, 10, 'RESOURCE_URANIUM');

-- ===========================================================================
-- 3.2 СБАЛАНСИРОВАННОЕ АРМИЯ ДЛЯ КАЖДОГО ПРОФИЛЯ ПОБЕДЫ
-- ===========================================================================
-- 3.2.1 Привязываем ПВО к научному коэффициенцу воздушной угрозы, не меняя родной класс поддержки
UPDATE Units 
SET PseudoYieldType = 'PSEUDOYIELD_UNIT_AIR_COMBAT' 
WHERE UnitType IN ('UNIT_ANTIAIR_GUN', 'UNIT_MOBILE_SAM');

-- 3.2.1.2 Повышение боевой мощи ПВО против самолетов
UPDATE Units SET AntiAirCombat = 95  WHERE UnitType = 'UNIT_ANTIAIR_GUN';
UPDATE Units SET AntiAirCombat = 105 WHERE UnitType = 'UNIT_MOBILE_SAM';

-- 3.2.1.3 Повышение пассивного бонуса защиты, который ПВО передает союзным войскам на соседних клетках
UPDATE GlobalParameters SET Value = 10 WHERE Name = 'COMBAT_ANTI_AIR_SUPPORT_BONUS_MODIFIER';

-- 3.2.1.4 Удаляем осадные и пехотные роли, чтобы ПВО не лезло под стены впереди армии
DELETE FROM UnitAiInfos 
WHERE UnitType IN ('UNIT_ANTIAIR_GUN', 'UNIT_MOBILE_SAM') 
AND AiType IN ('UNITTYPE_SIEGE_ALL', 'UNITTYPE_MELEE');

-- 3.2.2.1 Поднять разовую цену при найме ОБР и снизить содержание урана в ход
UPDATE Units_XP2 
SET ResourceCost = 10, ResourceMaintenanceAmount = 1 
WHERE UnitType = 'UNIT_GIANT_DEATH_ROBOT';

-- 3.2.2.2 Оптимальное содержание ОБЧР (24 золота), прогрессивное удорожание (+1500 молотков)
UPDATE Units 
SET Maintenance = 24, 
    Cost = 1500,
    CostProgressionModel = 'COST_PROGRESSION_PREVIOUS_COPIES',
    CostProgressionParam1 = 1500
WHERE UnitType = 'UNIT_GIANT_DEATH_ROBOT';

-- 3.2.3 Умеренный перевес ПВО внутри общего класса поддержки (без штрафов для дронов, конвоев и медиков)
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
('DefaultMilitaryUnits', 'UNIT_ANTIAIR_GUN', 1, 140), 
('DefaultMilitaryUnits', 'UNIT_MOBILE_SAM',  1, 140),
('AtomicUnits',          'UNIT_ANTIAIR_GUN', 1, 120),
('InformationUnits',     'UNIT_MOBILE_SAM',  1, 180);

-- 3.2.4 Общая база воздушной армии
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES 
('DefaultMilitaryPseudoYields', 'PSEUDOYIELD_UNIT_AIR_COMBAT',   15);

-- 3.2.4.1 Специализация армий по 4 архетипам победы (возвращаем классы PromotionClasses для охвата всех уникальных юнитов DLC,
-- поштучно оставляем только юниты с изменёнными тегами и точечными ограничениями)
-- Общая база (умеренная авиация, тормоз спама ОБР, беззащитных аэростатов/дронов и юнитов ближнего боя)
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
('DefaultMilitaryUnits',        'UNIT_FIGHTER',                    1,   25),
('DefaultMilitaryUnits',        'UNIT_JET_FIGHTER',                1,   25),
('DefaultMilitaryUnits',        'UNIT_OBSERVATION_BALLOON',        0,  -25),
('DefaultMilitaryUnits',        'UNIT_DRONE',                      0,  -25),
('DefaultMilitaryUnits',        'UNIT_MEDIC',                      0,  -25),
('DefaultMilitaryUnits',        'UNIT_SUPPLY_CONVOY',              0,  -25),
('DefaultMilitaryUnits',        'UNIT_AT_CREW',                    0,  -20),
('DefaultMilitaryUnits',        'UNIT_MODERN_AT',                  0,  -20),
('DefaultMilitaryUnits',        'UNIT_MACHINE_GUN',                0,  -20),
('DefaultMilitaryUnits',        'UNIT_GIANT_DEATH_ROBOT',          0, -360),

-- 3.2.4.2 ВОЕННАЯ ПОБЕДА: Ударный кулак (классы кавалерии, осады и бомбардировщиков + тараны/башни + ОБР)
('MilitaryVictoryClasses',      'PROMOTION_CLASS_HEAVY_CAVALRY',   1,   55),
('MilitaryVictoryClasses',      'PROMOTION_CLASS_SIEGE',           1,   50),
('MilitaryVictoryClasses',      'PROMOTION_CLASS_AIR_BOMBER',      1,   50),
('MilitaryVictoryUnits',        'UNIT_BATTERING_RAM',              1,   35),
('MilitaryVictoryUnits',        'UNIT_SIEGE_TOWER',                1,   35),
('MilitaryVictoryUnits',        'UNIT_GIANT_DEATH_ROBOT',          0, -380),

-- 3.2.4.3 НАУЧНАЯ ПОБЕДА: Передовая технологическая армия (классы истребителей и брони + ПВО + ОБР)
('ScientificClasses',           'PROMOTION_CLASS_AIR_FIGHTER',     1,   45),
('ScientificClasses',           'PROMOTION_CLASS_HEAVY_CAVALRY',   1,   35),
('ScientificUnits',             'UNIT_ANTIAIR_GUN',                1,  120),
('ScientificUnits',             'UNIT_MOBILE_SAM',                 1,  120),
('ScientificUnits',             'UNIT_GIANT_DEATH_ROBOT',          0, -780),

-- 3.2.4.4 КУЛЬТУРНАЯ ПОБЕДА: Глубокая оборонка (классы стрелков и ПТО + Стены + ПВО + ОБР)
('CulturalPseudoYields',        'PSEUDOYIELD_CITY_DEFENSES',       1,   60),
('CulturalClasses',             'PROMOTION_CLASS_ANTI_CAVALRY',    1,   25),
('CulturalClasses',             'PROMOTION_CLASS_RANGED',          1,   40),
('CulturalUnits',               'UNIT_ANTIAIR_GUN',                1,  120),
('CulturalUnits',               'UNIT_MOBILE_SAM',                 1,  120),
('CulturalUnits',               'UNIT_GIANT_DEATH_ROBOT',          0, -580),

-- 3.2.4.5 РЕЛИГИОЗНАЯ ПОБЕДА: Сбалансированная армия (классы пехоты, лёгкой кавалерии и осады + ПВО + ОБР)
('ReligiousClasses',            'PROMOTION_CLASS_MELEE',           1,   35),
('ReligiousClasses',            'PROMOTION_CLASS_LIGHT_CAVALRY',   1,   30),
('ReligiousClasses',            'PROMOTION_CLASS_SIEGE',           1,   25),
('ReligiousUnits',              'UNIT_ANTIAIR_GUN',                1,  120),
('ReligiousUnits',              'UNIT_MOBILE_SAM',                 1,  120),
('ReligiousUnits',              'UNIT_GIANT_DEATH_ROBOT',          0, -580);

-- ===========================================================================
-- 3.3 ГИБКАЯ ОБОРОНА ГОРОДОВ ПО ТИПАМ ПОБЕДЫ (в чистых списках AiOperationTypes)
-- ===========================================================================
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES
('DefaultMilitaryOpTypes', 'CITY_ASSAULT', 2), 
('DefaultMilitaryOpTypes', 'OP_DEFENSE',   2),
('ScientificOpTypes',      'OP_DEFENSE',   1),
('CulturalOpTypes',        'OP_DEFENSE',   1),
('ReligiousOpTypes',       'OP_DEFENSE',   1);

-- ===========================================================================
-- 3.4 УМНЫЕ ПРОЕКТЫ ГОРОДОВ (Единая база + 4 Архетипа победы в чистых списках Projects)
-- ===========================================================================
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES 
('DefaultMilitaryProjects',   'PROJECT_ENHANCE_DISTRICT_COMMERCIAL_HUB',  25),
('DefaultMilitaryProjects',   'PROJECT_ENHANCE_DISTRICT_CAMPUS',          20),
('MilitaryVictoryProjects',   'PROJECT_ENHANCE_DISTRICT_ENCAMPMENT',      50),
('MilitaryVictoryProjects',   'PROJECT_ENHANCE_DISTRICT_CAMPUS',          20),
('ScientificProjects',        'PROJECT_ENHANCE_DISTRICT_CAMPUS',          30),
('ScientificProjects',        'PROJECT_ENHANCE_DISTRICT_INDUSTRIAL_ZONE', 40), 
('CulturalProjects',          'PROJECT_ENHANCE_DISTRICT_THEATER',         50),
('CulturalProjects',          'PROJECT_ENHANCE_DISTRICT_COMMERCIAL_HUB',  20),
('ReligiousProjects',         'PROJECT_ENHANCE_DISTRICT_HOLY_SITE',       50);

-- ===========================================================================
-- 3.5 РЕЛИГИОЗНАЯ ПОБЕДА (Только для основателей религии)
-- ===========================================================================
-- Запрещаем включать религиозную стратегию тем, кто НЕ основал свою религию (убирает покупку чужих миссионеров и апостолов)
INSERT OR IGNORE INTO StrategyConditions (StrategyType, ConditionFunction, ThresholdValue, Forbidden, Disqualifier, Exclusive) VALUES 
('VICTORY_STRATEGY_RELIGIOUS_VICTORY', 'Founded Religion', 0, 0, 0, 0);

UPDATE AiFavoredItems SET Value = 0  WHERE ListType = 'ReligiousVictoryPseudoYields' AND Item = 'PSEUDOYIELD_GPP_PROPHET';
UPDATE AiFavoredItems SET Value = 50 WHERE ListType = 'ReligiousVictoryPseudoYields' AND Item = 'PSEUDOYIELD_UNIT_RELIGIOUS';
UPDATE AiFavoredItems SET Value = 40 WHERE ListType = 'ReligiousVictoryYields'       AND Item = 'YIELD_FAITH';

INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES 
('MedievalPseudoYields',         'PSEUDOYIELD_GPP_PROPHET',      -100),
('RenaissancePseudoYields',      'PSEUDOYIELD_GPP_PROPHET',      -100),
('ReligiousVictoryPseudoYields', 'PSEUDOYIELD_DIPLOMATIC_BONUS',  -20), 
('ReligiousUnits',               'UNIT_GURU',                     -35);

-- ===========================================================================
-- 3.5.1 УПРАВЛЕНИЕ АПОСТОЛАМИ И МИССИОНЕРАМИ ПО ПРОФИЛЯМ ПОБЕДЫ (БЕЗ ИНКВИЗИЦИИ)
-- ===========================================================================
INSERT OR IGNORE INTO AiListTypes (ListType) VALUES 
('DefaultMilitaryHomeland'),
('ReligiousHomeland');

INSERT OR IGNORE INTO AiLists (ListType, LeaderType, System) VALUES 
('DefaultMilitaryHomeland', 'TRAIT_LEADER_MAJOR_CIV', 'Homeland');

INSERT OR IGNORE INTO AiLists (ListType, System) VALUES 
('ReligiousHomeland', 'Homeland');

INSERT OR IGNORE INTO Strategy_Priorities (StrategyType, ListType) VALUES 
('VICTORY_STRATEGY_RELIGIOUS_VICTORY', 'ReligiousHomeland');

-- Найм: вне религиозной победы ИИ берёт штучных Апостолов для защиты веры и не тратит веру на миссионеров;
-- при религиозной победе — активно нанимает и Апостолов, и Миссионеров
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES 
('DefaultMilitaryUnits', 'UNIT_APOSTLE',     25),
('DefaultMilitaryUnits', 'UNIT_MISSIONARY', -35),
('ReligiousUnits',       'UNIT_APOSTLE',     55),
('ReligiousUnits',       'UNIT_MISSIONARY',  70);

-- Очередь действий в Homeland (в Default Homeland МЕНЬШЕЕ число = ВЫШЕ приоритет!):
-- Апостолы сразу берут повышения (30 - 15 = 15) и перехватывают чужих миссионеров на границе (50 - 15 = 35),
-- а при религиозной победе Missionary Move поднимается до 40 (70 - 30 = 40), чтобы волны обращений не застаивались дома
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES 
('DefaultMilitaryHomeland', 'Promotion',        -15),
('DefaultMilitaryHomeland', 'Religious Combat', -15),
('ReligiousHomeland',       'Missionary Move',  -30);

-- ===========================================================================
-- 3.6 МАКРО-КОНТРОЛЬ ПО ЭРАМ: ЩАДЯЩЕЕ ОГРАНИЧЕНИЕ ПОЗДНЕГО РАССЕЛЕНИЯ
-- ===========================================================================
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES 
('IndustrialPseudoYields',  'PSEUDOYIELD_CITY_BASE',     -15),
('IndustrialPseudoYields',  'PSEUDOYIELD_UNIT_SETTLER',  -80),
('ModernPseudoYields',      'PSEUDOYIELD_CITY_BASE',     -25),
('ModernPseudoYields',      'PSEUDOYIELD_UNIT_SETTLER', -350),
('AtomicPseudoYields',      'PSEUDOYIELD_CITY_BASE',     -35),
('AtomicPseudoYields',      'PSEUDOYIELD_UNIT_SETTLER', -650),
('InformationPseudoYields', 'PSEUDOYIELD_CITY_BASE',     -45),
('InformationPseudoYields', 'PSEUDOYIELD_UNIT_SETTLER', -950);

-- ===========================================================================
-- 3.7 УХОД ЗА КЛЕТКАМИ В ПОЗДНИХ ЭРАХ (Стимул работы имеющихся строителей + мягкий тормоз спама)
-- ===========================================================================
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES 
('AtomicPseudoYields',      'PSEUDOYIELD_IMPROVEMENT',  35),
('AtomicUnits',             'UNIT_BUILDER',            -15),
('InformationPseudoYields', 'PSEUDOYIELD_IMPROVEMENT',  45),
('InformationUnits',        'UNIT_BUILDER',            -20);

-- ===========================================================================
-- 3.7.1 ВЫЖИВАЕМОСТЬ И СТРАХ СТРОИТЕЛЕЙ (ОБЗОР, ПОБЕГ ОТ ОПАСНОСТИ И ДАЛЬНОСТЬ ВОЗВРАТА)
-- ===========================================================================
-- 3.7.1.1 Даём строителям обзор 3 (как у поселенцев), чтобы они на 1 клетку раньше замечали врага и убегали
UPDATE Units 
SET BaseSightRange = 3 
WHERE UnitType = 'UNIT_BUILDER';

-- 3.7.1.2 Выставляем нейтральный/умеренный приоритет побега от опасности (Move to Safety):
-- 10 для основных держав (чтобы строители убегали, но штурмующие армии с весами 65-85 не тормозили, 
-- поскольку действие распространяется для всех юнитов в игре, включая боевые)
-- и 25 для городов-государств (точное имя списка 'Minor Civ Tactical' из DebugGameplay.sqlite)
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES 
('DefaultMilitaryTactics', 'Move to Safety', 10),
('Minor Civ Tactical',     'Move to Safety', 25);

-- 3.7.1.3 Ограничиваем дальность пешего возврата захваченных/освобождённых строителей (Civilian Builder Capture) до 15 клеток,
-- чтобы они не шастали через полкарты и вражеские территории к далёким городам
UPDATE AiOperationDefs 
SET MaxTargetDistInWorld = 15 
WHERE OperationName = 'Civilian Builder Capture';

-- ===========================================================================
-- 3.8 РАЗГОН ЗАСТРОЙКИ ПО МЕРЕ РОСТА НАСЕЛЕНИЯ ГОРОДОВ (начиная со Средневековья)
-- ===========================================================================
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES 
('MedievalPseudoYields',    'PSEUDOYIELD_IMPROVEMENT',  25),
('RenaissancePseudoYields', 'PSEUDOYIELD_IMPROVEMENT',  35);

-- ===========================================================================
-- 3.9 СТРОИТЕЛЬСТВО АЭРОДРОМОВ И КОНТРОЛЬ ТАНКОВ (в чистых списках Districts и Units)
-- ===========================================================================
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES 
('ScientificInfrastructure',  'DISTRICT_AERODROME',  35),
('StrategyRapidMobilization', 'UNIT_TANK',          -65);

-- ===========================================================================
-- 3.10 ПРОФИЛЬНАЯ ИНФРАСТРУКТУРА ПО ФОРМУЛЕ «ФУНДАМЕНТ (ЗОЛОТО+НАУКА) + 3 ОПОРЫ»
-- (Откалибровано под PSEUDOYIELD_DISTRICT = 2.2, чтобы районы не перебивали юниты на 8000+ очков)
-- ===========================================================================
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES 
-- Единый фундамент для всех наций (Золото + Наука + Гавань)
('DefaultMilitaryDistricts', 'DISTRICT_COMMERCIAL_HUB',  1, 25),
('DefaultMilitaryDistricts', 'DISTRICT_CAMPUS',          0, 20),
('DefaultMilitaryDistricts', 'DISTRICT_HARBOR',          0, 15),

-- Военная победа (3 опоры: Лагерь + Наука + Гавань)
('MilitaryVictoryDistricts', 'DISTRICT_ENCAMPMENT',      1, 45),
('MilitaryVictoryDistricts', 'DISTRICT_CAMPUS',          0, 20),
('MilitaryVictoryDistricts', 'DISTRICT_HARBOR',          0, 15),

-- Научная победа (3 опоры: Наука + Промзона + Лагерь)
('ScientificInfrastructure', 'DISTRICT_CAMPUS',          1, 20),
('ScientificInfrastructure', 'DISTRICT_INDUSTRIAL_ZONE', 0, 45),
('ScientificInfrastructure', 'DISTRICT_ENCAMPMENT',      0, 15),

-- Культурная победа (3 опоры: Культура + Золото + Вера)
('CulturalInfrastructure',   'DISTRICT_THEATER',         1, 35),
('CulturalInfrastructure',   'DISTRICT_COMMERCIAL_HUB',  0, 20),
('CulturalInfrastructure',   'DISTRICT_HOLY_SITE',       0, 15),

-- Религиозная победа (3 опоры: Вера + Культура + Наука)
('ReligiousDistricts',       'DISTRICT_HOLY_SITE',       1, 45),
('ReligiousDistricts',       'DISTRICT_THEATER',         0, 25),
('ReligiousDistricts',       'DISTRICT_CAMPUS',          0, 15);

-- ===========================================================================
-- 3.11 БОРЬБА С ВАРВАРАМИ ПО ЭРАМ И ЗАЩИТА ТЫЛА
-- ===========================================================================
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES 
('DefaultMilitaryTactics',      'Attack Camps',                   75),
('DefaultMilitaryOpTypes',      'ATTACK_BARBARIANS',               2),
('DefaultMilitaryPseudoYields', 'PSEUDOYIELD_CLEAR_BANDIT_CAMPS', 50),
('MedievalPseudoYields',        'PSEUDOYIELD_CLEAR_BANDIT_CAMPS', 80), 
('RenaissancePseudoYields',     'PSEUDOYIELD_CLEAR_BANDIT_CAMPS', 60);

UPDATE AiOperationDefs 
SET Priority = 4, MinOddsOfSuccess = 0.35, MaxTargetDistInArea = 35 
WHERE OperationName = 'Attack Barb Camp';

-- 3.11.1 Запрещаем зачистку варваров артиллерией
INSERT OR REPLACE INTO OpTeamRequirements (TeamName, AiType, MinNumber, MaxNumber, MaxPercentage) VALUES 
('Simple Early Attack Force', 'UNITTYPE_SIEGE',     0, 0, 0.0),
('Simple Early Attack Force', 'UNITTYPE_SIEGE_ALL', 0, 0, 0.0);

-- ===========================================================================
-- 3.12 СБАЛАНСИРОВАННЫЙ ШТУРМ ГОРОДОВ И ОСАДНАЯ ДИСЦИПЛИНА (Для всех держав)
-- ===========================================================================
-- 3.12.1 Численность отряда (MustHaveUnits), минимальный шанс успеха (MinOddsOfSuccess) и снятие лимита дальности (MaxTarget)
-- (база 5, 0.50; 10, 0.60; 3, 0.25; 6, 0.40)
UPDATE AiOperationDefs 
SET MustHaveUnits = 5, MinOddsOfSuccess = 0.30, MaxTargetDistInArea = -1, MaxTargetDistInWorld = -1 
WHERE OperationName = 'Attack Enemy City';

UPDATE AiOperationDefs 
SET MustHaveUnits = 4, MinOddsOfSuccess = 0.25, MaxTargetDistInArea = -1, MaxTargetDistInWorld = -1 
WHERE OperationName = 'Wartime Attack Enemy City';

UPDATE AiOperationDefs 
SET MustHaveUnits = 6, MinOddsOfSuccess = 0.30, MaxTargetDistInArea = -1, MaxTargetDistInWorld = -1 
WHERE OperationName = 'Attack Walled City';

UPDATE AiOperationDefs 
SET MustHaveUnits = 5, MinOddsOfSuccess = 0.33, MaxTargetDistInArea = -1, MaxTargetDistInWorld = -1 
WHERE OperationName = 'Wartime Attack Walled City';

-- 3.12.2 Пороги перевеса сил для начала атаки (InitialStrengthAdvantage) и удержания осады без отступления (OngoingStrengthAdvantage)
-- (база 2.0, 4.0; 1.0, 6.0)
UPDATE AiOperationTeams 
SET InitialStrengthAdvantage = 1.3, OngoingStrengthAdvantage = 1.2 
WHERE TeamName = 'City Attack Force' AND OperationName = 'Attack Walled City';

UPDATE AiOperationTeams 
SET InitialStrengthAdvantage = 1.0, OngoingStrengthAdvantage = 1.4 
WHERE TeamName = 'City Attack Force' AND OperationName = 'Wartime Attack Walled City';

-- ===========================================================================
-- 3.13 СНЯТИЕ ЗАПРЕТОВ REAL STRATEGY И БАЗОВАЯ АКТИВАЦИЯ АВИАЦИИ ИИ
-- ===========================================================================
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES 
('RSTDefenseUnitBuilds', 'PROMOTION_CLASS_SUPPORT',    1, 50),
('RSTDefenseUnitBuilds', 'PROMOTION_CLASS_AIR_BOMBER', 1, 25);

UPDATE AllowedMoves SET IsHomeland = 1                 WHERE AllowedMoveType = 'Air Deploy';
UPDATE AllowedMoves SET IsHomeland = 1, IsTactical = 1 WHERE AllowedMoveType = 'Air Rebase';

-- В Default Homeland меньшее число = раньше в очереди хода (ставится в начало списка 1..120 для мирного патрулирования)
--INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES 
--('Default Homeland',       'Air Deploy',  1,  5),
--('Default Homeland',       'Air Rebase',  1, 15);

INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES 
('DefaultMilitaryTactics', 'Air Deploy',  85),
('DefaultMilitaryTactics', 'Air Rebase',  30),
('DefaultMilitaryTactics', 'Air Assault', 70);

/*
-- 3.13.1 Добавляем авиации роль UNITTYPE_RANGED для корректного включения в отряды обороны и поддержки
INSERT OR IGNORE INTO UnitAiInfos (UnitType, AiType)
SELECT UnitType, 'UNITTYPE_RANGED'
FROM Units
WHERE Domain = 'DOMAIN_AIR';
*/

-- ===========================================================================
-- 4. АКТИВАЦИЯ ВОЕННОЙ ПОБЕДЫ (Ступенчатая экспансия + Финальный дожим)
-- ===========================================================================
-- 4.1 Базовая стратегия военной победы ИИ: при достижении порога переключает лидера
-- в режим тотальной войны (Exclusive) и отключает мирные пути развития
-- Требуется 3 условия для активации военного профиля (Following) и 4 условия для лидеров с мирной повесткой
UPDATE Strategies 
SET NumConditionsNeeded = 4 
WHERE StrategyType = 'VICTORY_STRATEGY_MILITARY_VICTORY';

-- 4.1.2 Очистка стандартных условий активации
DELETE FROM StrategyConditions 
WHERE StrategyType = 'VICTORY_STRATEGY_MILITARY_VICTORY';

-- 4.1.3 Новые условия (2 ступени): 3/4 боевых (Following) + 1 триггер (Exclusive)
-- (если держава находится в состоянии войны или захвачено минимум 2 столицы, причем в число захваченных также входят города-государства)
INSERT INTO StrategyConditions (StrategyType, ConditionFunction, ThresholdValue, Forbidden, Disqualifier, Exclusive) VALUES 
('VICTORY_STRATEGY_MILITARY_VICTORY', 'Has Taken Capital',  2, 0, 0, 1), -- Захвачено 2+ столицы (включает режим катка Exclusive)
('VICTORY_STRATEGY_MILITARY_VICTORY', 'Has Opponents',      2, 0, 0, 0), -- Есть минимум 2 живых соперника-мажора
('VICTORY_STRATEGY_MILITARY_VICTORY', 'Next Lower Score',   0, 0, 0, 0), -- Игрок не на последнем месте по очкам
('VICTORY_STRATEGY_MILITARY_VICTORY', 'Leads Military',    15, 0, 0, 0), -- Армия сильнее соседей минимум на 15%
('VICTORY_STRATEGY_MILITARY_VICTORY', 'Major Civ Wars',     1, 0, 0, 0), -- Игрок уже воюет минимум с 1 цивилизацией-мажором
('VICTORY_STRATEGY_MILITARY_VICTORY', 'Is Not Major',       0, 0, 1, 0); -- Исключаем города-государства и варваров

-- 4.2 Дипломатическая настойчивость активной военной стратегии
DELETE FROM AiFavoredItems WHERE ListType = 'MilitaryVictoryDiplomatic';

INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES 
('MilitaryVictoryDiplomatic', 'DIPLOACTION_MAKE_PEACE',         0,  0),
('MilitaryVictoryDiplomatic', 'DIPLOACTION_DENOUNCE',           1, 35),
('MilitaryVictoryDiplomatic', 'DIPLOACTION_DECLARE_FORMAL_WAR', 1, 45);

-- 4.3 Веса завоевателей (активны во время волны как 1-ой ступени, так и 2-й во время дожима (Exclusive))
UPDATE AiFavoredItems SET Value = 6   WHERE ListType = 'MilitaryVictoryOperations'   AND Item = 'CITY_ASSAULT';
UPDATE AiFavoredItems SET Value = 45  WHERE ListType = 'MilitaryVictoryYields'       AND Item = 'YIELD_PRODUCTION';
UPDATE AiFavoredItems SET Value = 80  WHERE ListType = 'MilitaryVictoryPseudoYields' AND Item = 'PSEUDOYIELD_UNIT_COMBAT';
UPDATE AiFavoredItems SET Value = 25  WHERE ListType = 'MilitaryVictoryPseudoYields' AND Item = 'PSEUDOYIELD_UNIT_NAVAL_COMBAT';
UPDATE AiFavoredItems SET Value = 45  WHERE ListType = 'MilitaryVictoryPseudoYields' AND Item = 'PSEUDOYIELD_UNIT_AIR_COMBAT';
UPDATE AiFavoredItems SET Value = 350 WHERE ListType = 'MilitaryVictoryPseudoYields' AND Item = 'PSEUDOYIELD_CITY_ORIGINAL_CAPITAL';
UPDATE AiFavoredItems SET Value = -80 WHERE ListType = 'MilitaryVictoryPseudoYields' AND Item = 'PSEUDOYIELD_CITY_DEFENSES';
UPDATE AiFavoredItems SET Value = -30 WHERE ListType = 'MilitaryVictoryPseudoYields' AND Item = 'PSEUDOYIELD_DIPLOMATIC_BONUS';

INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES 
('RSTDefensePseudoYields',      'PSEUDOYIELD_CITY_DEFENSES',        40),
('RSTCatchingPseudoYields',     'PSEUDOYIELD_CITY_DEFENSES',        40),
('RSTEnoughPseudoYields',       'PSEUDOYIELD_CITY_BASE',           180),
('MilitaryVictoryPseudoYields', 'PSEUDOYIELD_STANDING_ARMY_NUMBER', 65),
('MilitaryVictoryPseudoYields', 'PSEUDOYIELD_STANDING_ARMY_VALUE',  85),
('MilitaryVictoryPseudoYields', 'PSEUDOYIELD_CITY_BASE',           140),

-- 4.4 Ступенчатый приоритет военных технологий (работает как в ваниле, так и с Real Tech Tree)
('MilitaryVictoryYields', 'YIELD_SCIENCE',         25), -- общий приоритет науки
('MilitaryVictoryTechs',  'TECH_IRON_WORKING',     60), -- Античность: мечи
('MilitaryVictoryTechs',  'TECH_STIRRUPS',         55), -- Средневековье: рыцари
('MilitaryVictoryTechs',  'TECH_GUNPOWDER',        50), -- Возрождение: порох
('MilitaryVictoryTechs',  'TECH_MILITARY_SCIENCE', 45), -- Пром. эра: кавалерия
('MilitaryVictoryTechs',  'TECH_RIFLING',          45), -- Пром. эра: нарезной ствол (мост к Стали)
('MilitaryVictoryTechs',  'TECH_STEEL',            40), -- Новейшее время: артиллерия и линкоры
('MilitaryVictoryTechs',  'TECH_COMBUSTION',       40), -- Новейшее время: танки и ДВС
('MilitaryVictoryTechs',  'TECH_FLIGHT',           40), -- Новейшее время: старт авиации
('MilitaryVictoryTechs',  'TECH_ADVANCED_FLIGHT',  35), -- Атомная эра: передовая авиация

-- 4.5 Усиливаем финансовую дисциплину для воюющих держав (список зарегистрирован в разделе 2)
('MilitaryVictorySavings', 'SAVING_SLUSH_FUND', 2),
('MilitaryVictorySavings', 'SAVING_PLOTS',     -1),
('MilitaryVictoryYields',  'YIELD_GOLD',       35);

-- 4.6 Удержание захваченных городов и столиц (+6 лояльности в оккупации только для ИИ)
INSERT OR IGNORE INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES 
('REQSET_AI_MILITARY_OCCUPIED_CITY', 'REQUIREMENTSET_TEST_ALL');

INSERT OR IGNORE INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES 
('REQSET_AI_MILITARY_OCCUPIED_CITY', 'CITY_IS_OCCUPIED_REQUIREMENT'),
('REQSET_AI_MILITARY_OCCUPIED_CITY', 'REQUIRES_PLAYER_IS_AI');

INSERT OR IGNORE INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES 
('MOD_AI_MILITARY_OCCUPIED_LOYALTY', 'MODIFIER_PLAYER_CITIES_ADJUST_IDENTITY_PER_TURN', 'REQSET_AI_MILITARY_OCCUPIED_CITY');

INSERT OR IGNORE INTO ModifierArguments (ModifierId, Name, Value) VALUES 
('MOD_AI_MILITARY_OCCUPIED_LOYALTY', 'Amount', '6');

INSERT OR IGNORE INTO TraitModifiers (TraitType, ModifierId) VALUES 
('TRAIT_LEADER_MAJOR_CIV', 'MOD_AI_MILITARY_OCCUPIED_LOYALTY');