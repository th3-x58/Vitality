# Exercise Database Documentation

- **Source File**: `assets/data/exercises.json`
- **Total Exercises**: 60 (5 per category across 12 categories; schema expandable to 100+ without code changes)
- **Illustrations**: 60 pose-specific humanised anatomical SVGs in `assets/illustrations/exercises/<id>.svg`

## Categories (12 × 5 = 60)
1. Warm-up exercises (`marching_in_place`, `arm_swings_shoulder_rolls`, `standing_trunk_twists`, `knee_lifts_warm_up`, `toe_taps_heel_digs`)
2. Joint mobility (`ankle_circles`, `hip_circles`, `cat_cow`, `thoracic_rotations`, `wrist_elbow_mobility`)
3. Dynamic stretching (`leg_swings_forward`, `world_greatest_stretch_mod`, `dynamic_chest_opener`, `inchworm_walkout`, `side_bends_reach`)
4. Static stretching (`hamstring_stretch`, `calf_stretch`, `hip_flexor_stretch`, `chest_doorway_stretch`, `upper_trapezius_neck_stretch`)
5. Core stability (`bird_dog`, `dead_bug`, `modified_plank`, `glute_bridge_march`, `pallof_band_hold`)
6. Lower-body strength (`chair_squats`, `glute_bridges`, `calf_raises`, `supported_step_ups`, `standing_hip_abduction`)
7. Upper-body strength (`wall_push_ups`, `incline_push_ups`, `band_bicep_curls`, `band_overhead_press`, `tricep_chair_dips_mod`)
8. Back strengthening (`band_seated_row`, `prone_y_t_raises`, `superman_alternating`, `wall_angels`, `band_pull_aparts`)
9. Functional movements (`sit_to_stand`, `supported_split_squat`, `hip_hinge_drill`, `farmer_carry_walk`, `diagonal_woodchop`)
10. Cardiovascular exercises (`gentle_walking`, `brisk_walking`, `stationary_cycling`, `step_touch_cardio`, `interval_brisk_walk`)
11. Balance and coordination (`heel_to_toe_walking`, `supported_single_leg_balance`, `weight_shifts_lateral`, `clock_reach_balance`, `standing_march_pause`)
12. Cool-down and recovery (`diaphragmatic_breathing`, `childs_pose_supported`, `supine_knee_to_chest`, `supine_gentle_twist`, `seated_forward_unwind`)

## JSON Schema Fields per Exercise
`id`, `name`, `category`, `difficulty`, `requiredEquipment`, `primaryMuscles`, `secondaryMuscles`, `bodyRegions`, `anatomyPrimary`, `anatomySecondary`, `benefits`, `startingPosition`, `executionInstructions`, `breathingInstructions`, `sets`, `repetitions`, `durationSeconds`, `isTimeBased`, `restSeconds`, `commonMistakes`, `safetyPrecautions`, `easierVariation`, `harderVariation`, `illustrationAsset`, `contraindications`, `contraindicationNotes`, `goalTags`, `locations`, `metValue`.

## Anatomical Colour Convention
- **Warm Yellow (`#F2C14E`)**: Primary muscles or body regions targeted.
- **Deep Maroon (`#641E35`)**: Secondary supporting muscles & directional movement arrows.
- **Neutral Grey (`#C8C3BA`)**: Remaining anatomical structures.
