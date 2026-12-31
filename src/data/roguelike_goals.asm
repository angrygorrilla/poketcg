; goals of the battles of a run (see engine/roguelike.asm)
MACRO run_goal
	db \1 ; RUN_GOAL_* flags
	tx \2 ; name
	tx \3 ; description
ENDM

RunGoals:
	table_width 5
	run_goal 0,                             RunNoGoalName,        RunNoGoalDescription
	run_goal RUN_GOAL_DECK,                 RunFewEvolutionsName, RunFewEvolutionsDescription
	run_goal RUN_GOAL_DECK,                 RunFewTrainersName,   RunFewTrainersDescription
	run_goal 0,                             RunQuickWinName,      RunQuickWinDescription
	run_goal 0,                             RunFullBenchName,     RunFullBenchDescription
	run_goal RUN_GOAL_DECK | RUN_GOAL_HARD, RunOneTypeName,       RunOneTypeDescription
	run_goal RUN_GOAL_DECK | RUN_GOAL_HARD, RunOnlyExName,        RunOnlyExDescription
	run_goal RUN_GOAL_HARD,                 RunNoKnockOutsName,   RunNoKnockOutsDescription
	run_goal RUN_GOAL_HARD,                 RunDrawItAllName,     RunDrawItAllDescription
	assert_table_length NUM_RUN_GOALS + 1
