-- ===========================================================================
-- ФЛОТ, ТАКТИКА, ШТУРМ, ЯДЕРНЫЙ АРСЕНАЛ, ПОСЛЫ И ЗАЩИТА ОТ ПОТОПОВ
-- ===========================================================================

-- ===========================================================================
-- 1. РЕГИСТРАЦИЯ УНИКАЛЬНЫХ СПИСКОВ И СИСТЕМ МОДУЛЯ (Строго 1 System на 1 ListType)
-- ===========================================================================
INSERT OR IGNORE INTO AiListTypes (ListType) VALUES 
('MinorCivBuildings'),
('DefaultMilitaryBuildings'),
('DefaultMilitaryPseudoYields'),
('MilitaryVictoryUnits'),
('IndustrialUnits'),
('ModernUnits'),
('ScienceCoalBuildings'),
('MilitaryCoalBuildings'),
('CultureCoalBuildings'),
('ReligiousCoalBuildings'),
('IndustrialCoalBuildings'),
('ModernCoalBuildings'),
('AtomicCoalBuildings'),
('InformationCoalBuildings');

-- Базовые списки привязываем напрямую к TRAIT_LEADER_MAJOR_CIV (основные державы) и MINOR_CIV_DEFAULT_TRAIT (ГГ)
INSERT OR IGNORE INTO AiLists (ListType, LeaderType, System) VALUES 
('DefaultMilitaryBuildings',    'TRAIT_LEADER_MAJOR_CIV',  'Buildings'),
('DefaultMilitaryPseudoYields', 'TRAIT_LEADER_MAJOR_CIV',  'PseudoYields'),
('MinorCivBuildings',           'MINOR_CIV_DEFAULT_TRAIT', 'Buildings');

-- Списки побед и эпох регистрируем для подключения через Strategy_Priorities
INSERT OR IGNORE INTO AiLists (ListType, System) VALUES 
('MilitaryVictoryUnits',     'Units'),
('IndustrialUnits',          'Units'),
('ModernUnits',              'Units'),
('ScienceCoalBuildings',     'Buildings'),
('MilitaryCoalBuildings',    'Buildings'),
('CultureCoalBuildings',     'Buildings'),
('ReligiousCoalBuildings',   'Buildings'),
('IndustrialCoalBuildings',  'Buildings'),
('ModernCoalBuildings',      'Buildings'),
('AtomicCoalBuildings',      'Buildings'),
('InformationCoalBuildings', 'Buildings');

INSERT OR IGNORE INTO Strategy_Priorities (StrategyType, ListType) VALUES 
('STRATEGY_INDUSTRIAL_CHANGES',        'IndustrialUnits'),
('STRATEGY_MODERN_CHANGES',            'ModernUnits'),
('VICTORY_STRATEGY_MILITARY_VICTORY',  'MilitaryVictoryUnits'),
('VICTORY_STRATEGY_SCIENCE_VICTORY',   'ScienceCoalBuildings'),
('VICTORY_STRATEGY_MILITARY_VICTORY',  'MilitaryCoalBuildings'),
('VICTORY_STRATEGY_CULTURAL_VICTORY',  'CultureCoalBuildings'),
('VICTORY_STRATEGY_RELIGIOUS_VICTORY', 'ReligiousCoalBuildings'),
('STRATEGY_INDUSTRIAL_CHANGES',        'IndustrialCoalBuildings'),
('STRATEGY_MODERN_CHANGES',            'ModernCoalBuildings'),
('STRATEGY_ATOMIC_CHANGES',            'AtomicCoalBuildings'),
('STRATEGY_INFORMATION_CHANGES',       'InformationCoalBuildings');

-- ===========================================================================
-- 2. МОРСКОЕ ПРЕВОСХОДСТВО, ОБСТРЕЛ ПОБЕРЕЖЬЯ, ОБОРОНА ГОРОДОВ И АВИАНОСЦЫ
-- ===========================================================================
/*
Удаляем из списка приоритетных целей для найма авианосцев ИИ (ИИ не способен базировать авиацию на палубу)
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES 
('DefaultMilitaryUnits', 'UNIT_AIRCRAFT_CARRIER', 0, 999);
*/
-- ===========================================================================
-- 2.1 ШТУЧНЫЕ АВИАНОСЦЫ (БЕЗ СПАМА И БЕЗ БЛОКИРОВКИ ШТУРМОВЫХ ОТРЯДОВ)
-- ===========================================================================
-- 2.1.1 Блокируем мирным державам строить авианосцы, завоеватели должны строть штучно
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES 
('DefaultMilitaryUnits',        'UNIT_AIRCRAFT_CARRIER', 0, -999),
('MilitaryVictoryUnits',        'UNIT_AIRCRAFT_CARRIER', 0, 1034);

-- Персональный тег для авианосца, чтобы запретить ему занимать боевые слоты в штурмовых отрядах
INSERT OR IGNORE INTO UnitAiTypes (AiType) VALUES ('UNITTYPE_AIRCRAFT_CARRIER');
INSERT OR IGNORE INTO UnitAiInfos (UnitType, AiType) VALUES ('UNIT_AIRCRAFT_CARRIER', 'UNITTYPE_AIRCRAFT_CARRIER');

DELETE FROM OpTeamRequirements 
WHERE AiType = 'UNITTYPE_AIRCRAFT_CARRIER' 
  AND TeamName IN ('City Attack Force', 'Simple City Attack Force', 'City Naval Attack Force', 'Naval Superiority Force');

INSERT INTO OpTeamRequirements (TeamName, AiType, MinNumber, MaxNumber, MinPercentage, MaxPercentage) VALUES 
('City Attack Force',        'UNITTYPE_AIRCRAFT_CARRIER', 0, 0, 0.0, 0.0),
('Simple City Attack Force', 'UNITTYPE_AIRCRAFT_CARRIER', 0, 0, 0.0, 0.0),
('City Naval Attack Force',  'UNITTYPE_AIRCRAFT_CARRIER', 0, 0, 0.0, 0.0),
('Naval Superiority Force',  'UNITTYPE_AIRCRAFT_CARRIER', 0, 1, 0.0, 1.0);

-- 2.1.2 Приоритеты найма боевых кораблей
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES 
('DefaultMilitaryPseudoYields', 'PSEUDOYIELD_UNIT_NAVAL_COMBAT', 25),
('DefaultMilitaryUnits',        'UNIT_MISSILE_CRUISER',          15),
('MilitaryVictoryUnits',        'UNIT_MISSILE_CRUISER',          25);

-- 2.2 Назначаем линкорам и ракетным крейсерам осадную роль UNITTYPE_SIEGE_ALL для обстрела прибрежных городов
INSERT OR IGNORE INTO UnitAiInfos (UnitType, AiType) VALUES 
('UNIT_BATTLESHIP',             'UNITTYPE_SIEGE_ALL'),
('UNIT_BRAZILIAN_MINAS_GERAES', 'UNITTYPE_SIEGE_ALL'),
('UNIT_MISSILE_CRUISER',        'UNITTYPE_SIEGE_ALL');

-- 2.2.1 Морская бомбардировка: +15 к силе линкоров, Минас Жераес и ракетных крейсеров ТОЛЬКО против укрепрайонов и городов
INSERT OR IGNORE INTO Tags (Tag, Vocabulary) VALUES 
('CLASS_HEAVY_NAVAL_BOMBARD', 'ABILITY_CLASS');

INSERT OR IGNORE INTO Types (Type, Kind) VALUES 
('ABILITY_NAVAL_BOMBARDMENT_DISTRICTS', 'KIND_ABILITY');

INSERT OR IGNORE INTO TypeTags (Type, Tag) VALUES 
('UNIT_BATTLESHIP',                     'CLASS_HEAVY_NAVAL_BOMBARD'),
('UNIT_BRAZILIAN_MINAS_GERAES',         'CLASS_HEAVY_NAVAL_BOMBARD'),
('UNIT_MISSILE_CRUISER',                'CLASS_HEAVY_NAVAL_BOMBARD'),
('ABILITY_NAVAL_BOMBARDMENT_DISTRICTS', 'CLASS_HEAVY_NAVAL_BOMBARD');

INSERT OR IGNORE INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive) VALUES 
('ABILITY_NAVAL_BOMBARDMENT_DISTRICTS', 'LOC_ABILITY_NAVAL_BOMBARDMENT_NAME', 'LOC_ABILITY_NAVAL_BOMBARDMENT_DESC', 0);

INSERT OR IGNORE INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES 
('ABILITY_NAVAL_BOMBARDMENT_DISTRICTS', 'MOD_NAVAL_RANGED_VS_DISTRICTS');

INSERT OR IGNORE INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES 
('MOD_NAVAL_RANGED_VS_DISTRICTS', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'UNIT_ATTACKING_DISTRICT_REQUIREMENTS');

INSERT OR IGNORE INTO ModifierArguments (ModifierId, Name, Value) VALUES 
('MOD_NAVAL_RANGED_VS_DISTRICTS', 'Amount', '15');

INSERT OR IGNORE INTO ModifierStrings (ModifierId, Context, Text) VALUES 
('MOD_NAVAL_RANGED_VS_DISTRICTS', 'Preview', '+{1_Amount} морская бомбардировка укреплений');

-- 2.3 Чисто морской штурм прибрежных городов (City Naval Attack Force = Team 1):
-- Сохраняем MinPercentage = 1.0 для UNITTYPE_NAVAL и MinNumber = 0 для UNITTYPE_MELEE,
-- чтобы линкоры, крейсеры и подлодки начинали обстрел сразу без ожидания сухопутной пехоты,
-- а эсминцы, броненосцы и каравеллы (UNITTYPE_MELEE + UNITTYPE_NAVAL) добивали и захватывали город
UPDATE OpTeamRequirements 
SET MinNumber = 0, MaxNumber = NULL, MinPercentage = 1.0, MaxPercentage = 1.0 
WHERE TeamName = 'City Naval Attack Force' AND AiType = 'UNITTYPE_NAVAL';

UPDATE OpTeamRequirements 
SET MinNumber = 0, MaxNumber = 3, MinPercentage = 0.0, MaxPercentage = 1.0 
WHERE TeamName = 'City Naval Attack Force' AND AiType = 'UNITTYPE_MELEE';

DELETE FROM OpTeamRequirements 
WHERE TeamName = 'City Naval Attack Force' AND AiType IN ('UNITTYPE_CIVILIAN_LEADER', 'UNITTYPE_SIEGE_ALL');

INSERT INTO OpTeamRequirements (TeamName, AiType, MinNumber, MaxNumber, MinPercentage, MaxPercentage) VALUES 
('City Naval Attack Force', 'UNITTYPE_CIVILIAN_LEADER', 0, 0, 0.0, 0.0), -- Убираем Великих полководцев/флотоводцев из слотов десанта
('City Naval Attack Force', 'UNITTYPE_SIEGE_ALL',       0, 3, 0.0, 1.0); -- Разрешаем до 3 линкоров/крейсеров в поддержке морского штурма

UPDATE AiOperationTeams 
SET InitialStrengthAdvantage = -2 
WHERE TeamName = 'City Naval Attack Force';

-- 2.3.1 Морской патруль (Naval Superiority): минимум 2 боевых корабля, приоритет 4 (ниже штурма с приоритетом 3)
UPDATE OpTeamRequirements 
SET MinNumber = 2 
WHERE TeamName = 'Naval Superiority Force' AND AiType = 'UNITTYPE_NAVAL';

UPDATE AiOperationDefs 
SET Priority = 4 
WHERE OperationName = 'Naval Superiority';

-- 2.3.2 Гарантированно разрешаем до 3 кораблей поддержки в сухопутных штурмах прибрежных городов (Team 0),
-- но запрещаем Великим людям занимать боевые слоты
DELETE FROM OpTeamRequirements 
WHERE TeamName IN ('Simple City Attack Force', 'City Attack Force') AND AiType IN ('UNITTYPE_NAVAL', 'UNITTYPE_CIVILIAN_LEADER');

INSERT INTO OpTeamRequirements (TeamName, AiType, MinNumber, MaxNumber, MinPercentage, MaxPercentage) VALUES 
('City Attack Force',        'UNITTYPE_NAVAL',           0, 3, 0.0, 1.0),
('Simple City Attack Force', 'UNITTYPE_NAVAL',           0, 3, 0.0, 1.0),
('City Attack Force',        'UNITTYPE_CIVILIAN_LEADER', 0, 0, 0.0, 0.0),
('Simple City Attack Force', 'UNITTYPE_CIVILIAN_LEADER', 0, 0, 0.0, 0.0);

-- 2.3.3 Очистка составов обороны городов и морского патруля от непрофильных юнитов
DELETE FROM OpTeamRequirements 
WHERE TeamName = 'City Defense' AND AiType IN ('UNITTYPE_NAVAL', 'UNITAI_EXPLORE', 'UNITTYPE_CIVILIAN_LEADER');

DELETE FROM OpTeamRequirements 
WHERE TeamName = 'Naval Superiority Force' AND AiType IN ('UNITTYPE_LAND_COMBAT', 'UNITTYPE_CIVILIAN', 'UNITTYPE_CIVILIAN_LEADER');

INSERT INTO OpTeamRequirements (TeamName, AiType, MinNumber, MaxNumber, MinPercentage, MaxPercentage) VALUES 
('City Defense',            'UNITTYPE_NAVAL',            0, 0, 0.0, 0.0), -- Запрет кораблей в сухопутной обороне городов
('City Defense',            'UNITAI_EXPLORE',            0, 0, 0.0, 0.0), -- Запрет разведчиков в гарнизонах обороны
('City Defense',            'UNITTYPE_CIVILIAN_LEADER',  0, 0, 0.0, 0.0), -- Запрет Великих полководцев и флотоводцев в слотах обороны
('Naval Superiority Force', 'UNITTYPE_LAND_COMBAT',      0, 0, 0.0, 0.0), -- Запрет сухопутных войск в морском патруле
('Naval Superiority Force', 'UNITTYPE_CIVILIAN',         0, 0, 0.0, 0.0), -- Запрет поселенцев и строителей в морском патруле (фикс бага из AI_Behavior_Trees)
('Naval Superiority Force', 'UNITTYPE_CIVILIAN_LEADER',  0, 0, 0.0, 0.0); -- Запрет Великих флотоводцев в слотах морского патруля

-- 2.3.3.1 -- Убираем Великих флотоводцев и авианосцы из береговой обороны (City Naval Defens), 
-- оставляя там только реальные боевые корабли и подлодки для защиты побережья
DELETE FROM OpTeamRequirements 
WHERE TeamName = 'City Naval Defense' AND AiType IN ('UNITTYPE_CIVILIAN_LEADER', 'UNITTYPE_AIRCRAFT_CARRIER');

INSERT INTO OpTeamRequirements (TeamName, AiType, MinNumber, MaxNumber, MinPercentage, MaxPercentage) VALUES 
('City Naval Defense', 'UNITTYPE_CIVILIAN_LEADER',  0, 0, 0.0, 0.0), -- Запрет Великих флотоводцев в береговой обороне
('City Naval Defense', 'UNITTYPE_AIRCRAFT_CARRIER', 0, 0, 0.0, 0.0); -- Запрет авианосцев в береговой обороне

-- 2.3.4 Сбрасываем ванильный минимум по UNITTYPE_MELEE у морского патруля, чтобы патруль мог состоять из любых 2 кораблей
UPDATE OpTeamRequirements 
SET MinNumber = 0 
WHERE TeamName = 'Naval Superiority Force' AND AiType IN ('UNITTYPE_MELEE', 'UNITTYPE_RANGED');

-- 2.4 Ограничение спама атомными подлодками прогрессивным удорожанием с каждой новой единицей (дизельные не устаревают и не апгрейдятся в атомные),
-- а также установлен найм в 5 урана, и раход на содержание 1 уран + 12 монет, дальность обзора до 3 клеток включительно
INSERT OR REPLACE INTO Units_XP2 (UnitType, ResourceCost, ResourceMaintenanceAmount, ResourceMaintenanceType) 
VALUES ('UNIT_NUCLEAR_SUBMARINE', 5, 1, 'RESOURCE_URANIUM');

DELETE FROM UnitUpgrades 
WHERE Unit = 'UNIT_SUBMARINE' AND UpgradeUnit = 'UNIT_NUCLEAR_SUBMARINE';

UPDATE Units 
SET MandatoryObsoleteTech = NULL 
WHERE UnitType = 'UNIT_SUBMARINE';

UPDATE Units 
SET StrategicResource     = 'RESOURCE_URANIUM',
    Maintenance           = 12,
    BaseSightRange        = 3,
    CostProgressionModel  = 'COST_PROGRESSION_PREVIOUS_COPIES',
    CostProgressionParam1 = 280
WHERE UnitType = 'UNIT_NUCLEAR_SUBMARINE';

-- ===========================================================================
-- 3. ПРОФИЛЬНАЯ ТАКТИКА ВЕДЕНИЯ БОЯ ПО АРХЕТИПАМ ПОБЕДЫ
-- ===========================================================================
-- 3.1  Базовая стратегия военной победы ИИ
-- Создаём список приоритета для лидеров с военной повесткой
INSERT OR IGNORE INTO AiListTypes (ListType) VALUES ('DominationLockConquerors');

-- Снижаем порог с 4 до 3 условий (-1): завоевателям хватает 3 условий для активации военного профиля без ожидания войн
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES 
('DominationLockConquerors', 'VICTORY_STRATEGY_MILITARY_VICTORY', 1, -1);

-- Привязываем сниженный порог к 19 лидерам-завоевателям
INSERT OR IGNORE INTO AiLists (ListType, LeaderType, System)
SELECT 'DominationLockConquerors', t.TraitType, 'Strategies'
FROM (
    SELECT 'TRAIT_LEADER_TO_WORLDS_END'          AS TraitType   UNION ALL -- Александр
    SELECT 'TRAIT_LEADER_AMBIORIX'                              UNION ALL -- Амбиорикс
    SELECT 'TRAIT_LEADER_BASIL'                                 UNION ALL -- Василий II
    SELECT 'TRAIT_LEADER_ARTHASHASTRA'                          UNION ALL -- Чандрагупта
    SELECT 'TRAIT_LEADER_FALL_BABYLON'                          UNION ALL -- Кир
    SELECT 'TRAIT_LEADER_GENGHIS_KHAN_ABILITY'                  UNION ALL -- Чингисхан
    SELECT 'CULTURE_KILLS_TRAIT'                                UNION ALL -- Горго
    SELECT 'TRAIT_LEADER_MELEE_COASTAL_RAIDS'                   UNION ALL -- Харальд Суровый
    SELECT 'TRAIT_LEADER_RAVEN_KING'                            UNION ALL -- Матьяш Корвин
    SELECT 'TRAIT_LEADER_GIFTS_FOR_TLATOANI'                    UNION ALL -- Монтесума
    SELECT 'TRAIT_LEADER_AMABUTHO'                              UNION ALL -- Чака
    SELECT 'TRAIT_LEADER_CAMPANA_ADMIRABLE'                     UNION ALL -- Симон Боливар
    SELECT 'TRAIT_LEADER_SULEIMAN_GOVERNOR'                     UNION ALL -- Сулейман Великолепный
    SELECT 'TRAIT_LEADER_KILLER_OF_CYRUS'                       UNION ALL -- Томирис
    SELECT 'TRAIT_LEADER_CAESAR'                                UNION ALL -- Юлий Цезарь
    SELECT 'TRAIT_LEADER_NADER_SHAH'                            UNION ALL -- Надир-шах
    SELECT 'TRAIT_LEADER_HARALD_ALT'                            UNION ALL -- Харальд Варяг
    SELECT 'TRAIT_LEADER_SALADIN_ALT'                           UNION ALL -- Саладин Султан
    SELECT 'TRAIT_LEADER_SULEIMAN_ALT'                                    -- Сулейман Мухтешем
) t
WHERE EXISTS (SELECT 1 FROM Traits WHERE TraitType = t.TraitType);

-- 3.1.1 Фокус на захват чужих столиц (19 завоевателей + 6 гибридных лидеров)
INSERT OR IGNORE INTO AiListTypes (ListType) VALUES ('ConquerorCapitalFocus');

INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES 
('ConquerorCapitalFocus', 'PSEUDOYIELD_CITY_ORIGINAL_CAPITAL', 1, 150);

INSERT OR IGNORE INTO AiLists (ListType, LeaderType, System)
SELECT 'ConquerorCapitalFocus', traits.LeaderType, 'PseudoYields'
FROM (
    SELECT 'TRAIT_LEADER_AGGRESSIVE_MILITARY' AS LeaderType UNION ALL -- 15 ванильных завоевателей
    SELECT 'TRAIT_LEADER_KILLER_OF_CYRUS'     AS LeaderType UNION ALL -- Томирис (Скифия)
    SELECT 'TRAIT_LEADER_CAMPANA_ADMIRABLE'   AS LeaderType UNION ALL -- Симон Боливар (Великая Колумбия)
    SELECT 'TRAIT_LEADER_BASIL'               AS LeaderType UNION ALL -- Василий II (Византия)
    SELECT 'TRAIT_LEADER_SALADIN_ALT'         AS LeaderType UNION ALL -- Саладин Султан (Аравия)
    -- Спорные/гибридные боевые лидеры (только фокус на столицы):
    SELECT 'TRAJANS_COLUMN_TRAIT'             AS LeaderType UNION ALL -- Траян (Рим)
    SELECT 'TRAIT_LEADER_HOLY_ROMAN_EMPEROR'  AS LeaderType UNION ALL -- Фридрих Барбаросса (Германия)
    SELECT 'TRAIT_LEADER_ADVENTURES_ENKIDU'   AS LeaderType UNION ALL -- Гильгамеш (Шумер)
    SELECT 'TRAIT_LEADER_LAUTARO_ABILITY'     AS LeaderType UNION ALL -- Лаутаро (Мапуче)
    SELECT 'TRAIT_LEADER_TRIEU'               AS LeaderType UNION ALL -- Ба Чьеу (Вьетнам)
    SELECT 'TRAIT_LEADER_LINCOLN'             AS LeaderType           -- Авраам Линкольн (США)
) traits
WHERE EXISTS (SELECT 1 FROM Traits WHERE TraitType = traits.LeaderType);

-- 3.1.1.2 Постоянный тактический профиль и приоритет Лагерей СТРОГО для 19 завоевателей (без дублирования черт и без спорных лидеров)
INSERT OR IGNORE INTO AiLists (ListType, LeaderType, System)
SELECT src.ListType, t.TraitType, src.System
FROM (
    SELECT 'TRAIT_LEADER_AGGRESSIVE_MILITARY' AS TraitType UNION ALL -- 15 ванильных завоевателей
    SELECT 'TRAIT_LEADER_KILLER_OF_CYRUS'     AS TraitType UNION ALL -- Томирис (Скифия)
    SELECT 'TRAIT_LEADER_CAMPANA_ADMIRABLE'   AS TraitType UNION ALL -- Симон Боливар (Великая Колумбия)
    SELECT 'TRAIT_LEADER_BASIL'               AS TraitType UNION ALL -- Василий II (Византия)
    SELECT 'TRAIT_LEADER_SALADIN_ALT'         AS TraitType           -- Саладин Султан (Аравия)
) t
CROSS JOIN (
    SELECT 'MilitaryVictoryTactics'   AS ListType, 'Tactics'   AS System UNION ALL
    SELECT 'MilitaryVictoryDistricts' AS ListType, 'Districts' AS System
) src
WHERE EXISTS (SELECT 1 FROM Traits WHERE TraitType = t.TraitType);

-- 3.2 Единая общая база тактики для всех держав (активация повышений, корпусов, полководцев и фокуса огня)
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES 
('DefaultMilitaryTactics', 'Promotion',               60), -- Мгновенное взятие повышений (+50 HP в бою)
('DefaultMilitaryTactics', 'Make Military Formation', 55), -- Сборка корпусов и армий прямо на фронте
('DefaultMilitaryTactics', 'Leader Formation',        50), -- Прикрепление полководцев/флотоводцев к войскам
('DefaultMilitaryTactics', 'Support Formation',       45), -- Сопровождение войск поддержкой и ПВО
('DefaultMilitaryTactics', 'Attack High Priority',    30), -- Фокус огня по опасным целям и подранкам (база)
('DefaultMilitaryTactics', 'Attack Medium Priority',  15), -- Добивание основных боевых отрядов
('DefaultMilitaryTactics', 'Attack Low Priority',    -15), -- Не распылять удары по второстепенным целям
('DefaultMilitaryTactics', 'Pillage District',        30), -- Тактическое разграбление районов
('DefaultMilitaryTactics', 'Pillage Improvement',     20), -- Тактическое разграбление клеток
('DefaultMilitaryTactics', 'Heal',                    25), -- Умеренное лечение и окапывание на месте
('DefaultMilitaryTactics', 'Wander',                 -30), -- Убираем бессмысленное блуждание юнитов
('DefaultMilitaryTactics', 'Wander Near City',       -40); -- Убираем бесцельное топтание вокруг городов

-- 3.2.1 ВОЕННАЯ ПОБЕДА: Натиск на районы/города, подавление артиллерии врага и массированная авиация
-- (Суммируется с DefaultMilitaryTactics, поэтому веса откалиброваны с учётом базовых значений)
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES 
('MilitaryVictoryTactics', 'Attack District',       85), -- Главный фокус: добивание районов и центров городов без стен
('MilitaryVictoryTactics', 'Attack High Priority',  35), -- Усиление фокуса по артиллерии и подранкам (30 + 35 = 65)
('MilitaryVictoryTactics', 'Air Assault',           75), -- Массированные бомбардировки
('MilitaryVictoryTactics', 'Air Rebase',            50), -- Быстрая переброска авиации к фронту
('MilitaryVictoryTactics', 'Air Deploy',            40), -- Воздушное прикрытие наступающих войск
('MilitaryVictoryTactics', 'Coastal Raid',          45), -- Морские десанты и грабёж побережья
('MilitaryVictoryTactics', 'Chase Target',          25), -- Умеренное преследование без отрыва от армии
('MilitaryVictoryTactics', 'Pillage District',      25), -- Подрыв экономики врага при осаде (30 + 25 = 55)
('MilitaryVictoryTactics', 'Support Formation',    -25), -- Снижаем прилипание ударных частей к обозам (45 - 25 = 20)
('MilitaryVictoryTactics', 'Heal',                 -15); -- Меньше пауз на лечение, больше натиска (25 - 15 = 10)

-- 3.2.3 НАУЧНАЯ ПОБЕДА: Воздушный щит, удержание позиций и диверсии по ресурсам
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES 
('ScientificTactics', 'Air Deploy',          90), -- Плотное воздушное прикрытие космодромов
('ScientificTactics', 'Heal',                15), -- Стойкая оборона на ключевых рубежах (25 + 15 = 40)
('ScientificTactics', 'Support Formation',   25), -- Прикрытие войск зенитками/ПВО (35 + 25 = 60)
('ScientificTactics', 'Pillage Improvement', 40), -- Выбивание шахт и нефти у агрессора (20 + 40 = 60)
('ScientificTactics', 'Chase Target',       -20); -- Не отрываться от своей линии обороны

-- 3.2.4 КУЛЬТУРНАЯ ПОБЕДА: Глухая эшелонированная оборона без вылазок
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES 
('CulturalTactics', 'Heal',                  25), -- Максимальное окапывание и живучесть под стенами (25 + 25 = 50)
('CulturalTactics', 'Air Deploy',            95), -- Глухая ПВО/истребительная защита городов
('CulturalTactics', 'Support Formation',     30), -- Плотные боевые порядки с поддержкой (35 + 30 = 65)
('CulturalTactics', 'Pillage Improvement',   25), -- Локальные контратаки по клеткам врага (20 + 25 = 45)
('CulturalTactics', 'Chase Target',         -40); -- Запрет выбегать из укреплений в погоню

-- 3.2.5 РЕЛИГИОЗНАЯ ПОБЕДА: Удержание границ и подрыв районов противника
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES 
('ReligiousTactics', 'Heal',                  10), -- Стойкое удержание позиций (25 + 10 = 35)
('ReligiousTactics', 'Air Deploy',            85), -- Прикрытие городов с воздуха
('ReligiousTactics', 'Support Formation',     15), -- Прикрытие армии на рубежах (35 + 15 = 50)
('ReligiousTactics', 'Pillage District',      30), -- Разграбление кампусов и промзон соперника (30 + 30 = 60)
('ReligiousTactics', 'Pillage Improvement',   30), -- (20 + 30 = 50)
('ReligiousTactics', 'Chase Target',         -20);

-- ===========================================================================
-- 4. БАЛАНСИРОВКА СОСТАВА ШТУРМОВЫХ ОТРЯДОВ И ПРИОРИТЕТОВ ЦЕЛЕЙ (На базе ванильного Operations.xml)
-- ===========================================================================
-- 4.1 Увеличиваем лимит одновременных осад во время войны до 4 на каждого противника
UPDATE AiFavoredItems SET Value = 4 WHERE ListType = 'PerWarOperationsLimits' AND Item = 'CITY_ASSAULT';

-- 4.1.1 Балансировка состава штурмового отряда:
-- Для открытых городов (Simple City Attack Force): 2-4 бойца и до 2 стрелков
UPDATE OpTeamRequirements 
SET MinNumber = 2, MaxNumber = 4 
WHERE TeamName = 'Simple City Attack Force' AND AiType = 'UNITTYPE_MELEE';

UPDATE OpTeamRequirements 
SET MinNumber = 0, MaxNumber = 2 
WHERE TeamName = 'Simple City Attack Force' AND AiType = 'UNITTYPE_RANGED';

-- 4.1.2 Для укрепленных городов (City Attack Force): 2-5 бойцов первой линии и ванильный безлимит на стрелков (Min = 1, Max = NULL),
-- чтобы пулемёты и пушки (у обоих тег UNITTYPE_RANGED) не блокировали друг друга
UPDATE OpTeamRequirements 
SET MinNumber = 2, MaxNumber = 5 
WHERE TeamName = 'City Attack Force' AND AiType = 'UNITTYPE_MELEE';

UPDATE OpTeamRequirements 
SET MinNumber = 1, MaxNumber = NULL 
WHERE TeamName = 'City Attack Force' AND AiType = 'UNITTYPE_RANGED';

-- 4.1.3 Осадный слот штурма (по умолчанию до 3 пушек/таранов/башен при наличии, 
-- но MinNumber = 0, чтобы штурм не зависал в постоянном Not Ready в поздних эпохах, когда требуется нефть)
UPDATE OpTeamRequirements 
SET MinNumber = 0, MaxNumber = 3 
WHERE TeamName = 'City Attack Force' AND AiType = 'UNITTYPE_SIEGE';

UPDATE OpTeamRequirements 
SET MinNumber = 1, MaxNumber = NULL 
WHERE TeamName = 'City Attack Force' AND AiType = 'UNITTYPE_SIEGE_ALL';

-- 4.1.4 Выравниваем осадную группу перед выходом на рубеж огня и сокращаем фазу выжидания:
-- сжимаем разброс юнитов в колонне (Unit distance, DefnId = 3) с 2 до 1 клетки в NodeId 14 и 41,
-- ставим 6 ходов на подход и обстрел (NodeId = 32) и порог отмены провала -6 в Фазе 2 (NodeId = 35)
UPDATE TreeData 
SET DefaultData = '6' 
WHERE TreeName = 'Siege City Assault' AND NodeId = 32 AND DefnId = 0 AND DefaultData = '15';

UPDATE TreeData 
SET DefaultData = '-6' 
WHERE TreeName = 'Siege City Assault' AND NodeId = 35 AND DefnId = 1 AND DefaultData = '-50';

UPDATE TreeData 
SET DefaultData = '1' 
WHERE TreeName = 'Siege City Assault' AND NodeId IN (14, 41) AND DefnId = 3 AND DefaultData = '2';

-- 4.1.5 Жесткий запрет пушек и таранов/башен в Simple City Attack Force (города без стен)
DELETE FROM OpTeamRequirements 
WHERE TeamName = 'Simple City Attack Force' AND AiType IN ('UNITTYPE_SIEGE', 'UNITTYPE_SIEGE_ALL');

INSERT INTO OpTeamRequirements (TeamName, AiType, MinNumber, MaxNumber, MaxPercentage) VALUES 
('Simple City Attack Force', 'UNITTYPE_SIEGE',     0, 0, 0.0),
('Simple City Attack Force', 'UNITTYPE_SIEGE_ALL', 0, 0, 0.0);

-- 4.1.6 Запрещаем осадным юнитам сидеть в тыловых гарнизонах (City Defense), чтобы их забирали в штурм
DELETE FROM OpTeamRequirements 
WHERE TeamName = 'City Defense' AND AiType IN ('UNITTYPE_SIEGE', 'UNITTYPE_SIEGE_ALL');

INSERT INTO OpTeamRequirements (TeamName, AiType, MinNumber, MaxNumber, MaxPercentage) VALUES 
('City Defense', 'UNITTYPE_SIEGE',     0, 0, 0.0),
('City Defense', 'UNITTYPE_SIEGE_ALL', 0, 0, 0.0);

-- 4.1.7 Связка ПВО и медиков с наземной армией:
--  Уравниваем скорость мобильного ЗРК (4) с танками/мотопехотой и даём 3 хода зениткам/медикам, чтобы ИИ не рвал связку на марше
UPDATE Units SET BaseMoves = 4 WHERE UnitType = 'UNIT_MOBILE_SAM';
UPDATE Units SET BaseMoves = 3 WHERE UnitType IN ('UNIT_ANTIAIR_GUN', 'UNIT_MEDIC');

-- 4.1.7.1 Упорядочиваем слоты поддержки (UNITTYPE_SIEGE_SUPPORT: ПВО, беспилотники, медики, тараны/башни):
-- до n-единиц в штурме укреплённых городов и 2 единицы в гарнизон обороны, чтобы ПВО и дроны не слонялись по карте как разведчики,
-- и 0 в штурме открытых городов без стен (MinNumber = 0 гарантирует, что штурм не ждёт поддержку для старта)
DELETE FROM OpTeamRequirements 
WHERE TeamName IN ('City Attack Force', 'City Defense', 'Simple City Attack Force') 
  AND AiType = 'UNITTYPE_SIEGE_SUPPORT';

INSERT INTO OpTeamRequirements (TeamName, AiType, MinNumber, MaxNumber, MinPercentage, MaxPercentage) VALUES 
('City Attack Force',        'UNITTYPE_SIEGE_SUPPORT', 0, NULL, 0.0, 1.0),
('City Defense',             'UNITTYPE_SIEGE_SUPPORT', 0, 2,    0.0, 1.0),
('Simple City Attack Force', 'UNITTYPE_SIEGE_SUPPORT', 0, 0,    0.0, 0.0);

-- 4.2 Авиация в обороне и штурме городов (до 3 истребителей в ПВО города, до 2 бомбардировщиков на штурм)
DELETE FROM OpTeamRequirements 
WHERE (TeamName = 'City Defense' AND AiType = 'UNITTYPE_AIR')
   OR (TeamName = 'City Attack Force' AND AiType = 'UNITTYPE_AIR_SIEGE');

INSERT INTO OpTeamRequirements (TeamName, AiType, MinNumber, MaxNumber, MinPercentage, MaxPercentage) VALUES 
('City Defense',      'UNITTYPE_AIR',       0, 3, 0.0, 1.0),
('City Attack Force', 'UNITTYPE_AIR_SIEGE', 0, 2, 0.0, 1.0);

-- 4.3 Запрещаем эскорт поселенцев бомбардировщиками, артиллерией и ОБР
DELETE FROM OpTeamRequirements 
WHERE TeamName = 'Settle City Team' AND AiType IN ('UNITTYPE_RANGED', 'UNITTYPE_SIEGE', 'UNITTYPE_SIEGE_ALL', 'UNITTYPE_GIANT_DEATH_ROBOT', 'UNITTYPE_AIR_SIEGE');

INSERT OR IGNORE INTO UnitAiTypes (AiType) VALUES ('UNITTYPE_GIANT_DEATH_ROBOT');
INSERT OR IGNORE INTO UnitAiInfos (UnitType, AiType) VALUES ('UNIT_GIANT_DEATH_ROBOT', 'UNITTYPE_GIANT_DEATH_ROBOT');

INSERT INTO OpTeamRequirements (TeamName, AiType, MinNumber, MaxNumber, MinPercentage, MaxPercentage) VALUES
('Settle City Team', 'UNITTYPE_RANGED',            0, 0, 0.0, 0.0),
('Settle City Team', 'UNITTYPE_SIEGE',             0, 0, 0.0, 0.0),
('Settle City Team', 'UNITTYPE_SIEGE_ALL',         0, 0, 0.0, 0.0),
('Settle City Team', 'UNITTYPE_GIANT_DEATH_ROBOT', 0, 0, 0.0, 0.0),
('Settle City Team', 'UNITTYPE_AIR_SIEGE',         0, 0, 0.0, 0.0);

-- 4.4 Ограничиваем Nuclear Attack до 1 носителя ядерного арсенала (чтобы операция не забирала все имеющиеся бомбардировщики)
UPDATE OpTeamRequirements 
SET MinNumber = 1, MaxNumber = 1 
WHERE TeamName = 'Nuclear Attack' AND AiType = 'UNITTYPE_NUCLEAR';

-- 4.5 Оживляем морской патруль (Naval Superiority Tree): разрешаем атаковать врагов по пути (Attack Along March = 1)
UPDATE TreeData 
SET DefaultData = '1' 
WHERE TreeName = 'Naval Superiority Tree' AND NodeId IN (5, 12) AND DefnId = 1 AND DefaultData = '0';

-- 4.6 Приводим штурм открытых городов (Early City Assault) к тем же таймингам отбоя провальной атаки, что и Siege City Assault
UPDATE TreeData 
SET DefaultData = '6' 
WHERE TreeName = 'Early City Assault' AND NodeId = 32 AND DefnId = 0 AND DefaultData = '15';

UPDATE TreeData 
SET DefaultData = '-6' 
WHERE TreeName = 'Early City Assault' AND NodeId = 35 AND DefnId = 1 AND DefaultData = '-50';

-- ===========================================================================
-- 5. УМЕНЬШЕННОЕ ЯДЕРНОЕ СДЕРЖИВАНИЕ, ВОЕННЫЕ ИНЖЕНЕРЫ И ФОРТ
-- ===========================================================================
-- Отучаем ИИ-инженеров спамить пустые клетки фортами
INSERT OR IGNORE INTO AiListTypes (ListType) VALUES ('DefaultMilitaryImprovements');
INSERT OR IGNORE INTO AiLists (ListType, LeaderType, System) VALUES 
('DefaultMilitaryImprovements', 'TRAIT_LEADER_MAJOR_CIV', 'Improvements');

INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES 
('DefaultMilitaryImprovements', 'IMPROVEMENT_FORT',           0,  -95);

INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES 
('AtomicPseudoYields',          'PSEUDOYIELD_NUCLEAR_WEAPON', 1,   10),
('InformationPseudoYields',     'PSEUDOYIELD_NUCLEAR_WEAPON', 1,   15),
('DefaultMilitaryBuildings',    'BUILDING_ARMORY',            1,   30),
('IndustrialUnits',             'UNIT_MILITARY_ENGINEER',     0,  -25), 
('ModernUnits',                 'UNIT_MILITARY_ENGINEER',     0,  -20), 
('AtomicUnits',                 'UNIT_MILITARY_ENGINEER',     0,  -40); 

-- ===========================================================================
-- 6. КОНКУРЕНЦИЯ ЗА ГОРОДА-ГОСУДАРСТВА (База 30 всем нациям + бонус +10 культуре)
-- ===========================================================================
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES 
('DefaultMilitaryPseudoYields', 'PSEUDOYIELD_INFLUENCE', 30),
('CultureVictoryPseudoYields',  'PSEUDOYIELD_INFLUENCE', 10);

-- ===========================================================================
-- 7. ЗАГРАЖДЕНИЯ ОТ НАВОДНЕНИЙ (ОСНОВНЫЕ ДЕРЖАВЫ И ГОРОДА-ГОСУДАРСТВА)
-- ===========================================================================
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES 
('DefaultMilitaryBuildings', 'BUILDING_FLOOD_BARRIER',  65),
('MinorCivBuildings',        'BUILDING_FLOOD_BARRIER', 150);

-- ===========================================================================
-- 8. СБАЛАНСИРОВАННОЕ РЕГУЛИРОВАНИЕ УГОЛЬНЫХ ЭЛЕКТРОСТАНЦИЙ ПО ПОБЕДАМ
-- ===========================================================================
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES 
-- 8.1 ДИФФЕРЕНЦИАЦИЯ ПО ТИПАМ ПОБЕДЫ (Исправленный баланс производства)
('ScienceCoalBuildings',     'BUILDING_COAL_POWER_PLANT', 0, -100), -- Научникам критически нужно производство под Космос
('MilitaryCoalBuildings',    'BUILDING_COAL_POWER_PLANT', 0, -250), -- Военным нужнее Линкоры, уголь бережем для флота
('CultureCoalBuildings',     'BUILDING_COAL_POWER_PLANT', 0, -350), -- Туристам нужен чистый воздух (смог режет престиж)
('ReligiousCoalBuildings',   'BUILDING_COAL_POWER_PLANT', 0, -400), -- Религия полностью сидит на покупках за Веру

-- 8.2 МАСШТАБИРОВАНИЕ НАЧИНАЯ С ЭРЫ ПОЯВЛЕНИЯ РЕСУРСА
('IndustrialCoalBuildings',  'BUILDING_COAL_POWER_PLANT', 0, -250), -- Промышленная эра: старт угля и ТЭЦ
('ModernCoalBuildings',      'BUILDING_COAL_POWER_PLANT', 0, -300), -- Новейшее время: пик дефицита, старт нефти
('AtomicCoalBuildings',      'BUILDING_COAL_POWER_PLANT', 0, -350), -- Атомный век: пора переходить на урановые АЭС
('InformationCoalBuildings', 'BUILDING_COAL_POWER_PLANT', 0, -400); -- Информационный век: уголь уходит в прошлое

-- ===========================================================================
-- Очистка
-- ===========================================================================
-- Автоматическая очистка дублей в AiFavoredItems: оставляем только последнюю запись (из нашего мода)
-- для каждой уникальной комбинации (ListType, Item, StringVal, MinDifficulty, MaxDifficulty)
DELETE FROM AiFavoredItems
WHERE rowid NOT IN (
    SELECT MAX(rowid)
    FROM AiFavoredItems
    GROUP BY
        ListType,
        Item,
        COALESCE(StringVal, ''),
        COALESCE(MinDifficulty, -999),
        COALESCE(MaxDifficulty, -999)
);
