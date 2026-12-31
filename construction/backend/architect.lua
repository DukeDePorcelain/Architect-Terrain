-- Architect alpha: independent addon using Mercenaries public runtime functions.
Architect = { index=1, records={}, ready=false, serial=0, limit=150 }
local A=Architect
A.catalog={
 {'Palisade','objects/manmade/structures/defensive/walls/palisade/palisade_wall_a_v3.cgf',-3},
 {'Barricade','objects/manmade/task_specific_props/combat/tarases/taras_a.cgf',0},
 {'Tent','objects/manmade/structures/living/tents/tent_small_forest_a.cgf',0},
 {'Round tent','objects/manmade/structures/living/tents/tent_big_round_a.cgf',0},
 {'House shell','objects/manmade/structures/living/houses/wooden/small_roof_to_ground_house_a.cgf',0},
 {'Barrel','objects/manmade/common_furniture/barrels/barrel_a.cgf',0},
 {'Chair','objects/manmade/common_furniture/chairs/low/chair_rustic_d.cgf',0},
 {'Bed','objects/manmade/common_furniture/beds/low/bed_shabby_a.cgf',0},
 {'Chest','objects/manmade/common_furniture/chests/chest-small-a.cgf',0},
 {'Stake','objects/manmade/structures/defensive/walls/palisade/palisade_wall_single_sharp.cgf',0},
}
A.categories={"Legacy","Houses","Fences","Wells","Furniture","Interior","Farm","Yard","Trees","Garden","Paths"}
for _,c in ipairs(A.catalog) do c[4]="Legacy" end
local extra={
 {"house_1s_2r_a","objects/manmade/structures/living/houses/house_1s_2r_a.cgf",0,"Houses"},
 {"house_1s_2r_b","objects/manmade/structures/living/houses/house_1s_2r_b.cgf",0,"Houses"},
 {"house_1s_3r_b","objects/manmade/structures/living/houses/house_1s_3r_b.cgf",0,"Houses"},
 {"house_1s_3r_c","objects/manmade/structures/living/houses/house_1s_3r_c.cgf",0,"Houses"},
 {"house_1s_3r_c_mirrored","objects/manmade/structures/living/houses/house_1s_3r_c_mirrored.cgf",0,"Houses"},
 {"house_1s_3r_d","objects/manmade/structures/living/houses/house_1s_3r_d.cgf",0,"Houses"},
 {"house_1s_3r_e","objects/manmade/structures/living/houses/house_1s_3r_e.cgf",0,"Houses"},
 {"house_1s_3r_f","objects/manmade/structures/living/houses/house_1s_3r_f.cgf",0,"Houses"},
 {"house_1s_3r_f_mirrored","objects/manmade/structures/living/houses/house_1s_3r_f_mirrored.cgf",0,"Houses"},
 {"house_1s_3r_g","objects/manmade/structures/living/houses/house_1s_3r_g.cgf",0,"Houses"},
 {"house_1s_3r_h","objects/manmade/structures/living/houses/house_1s_3r_h.cgf",0,"Houses"},
 {"house_1s_4r_a","objects/manmade/structures/living/houses/house_1s_4r_a.cgf",0,"Houses"},
 {"house_1s_4r_b","objects/manmade/structures/living/houses/house_1s_4r_b.cgf",0,"Houses"},
 {"house_1s_4r_b_mirrored","objects/manmade/structures/living/houses/house_1s_4r_b_mirrored.cgf",0,"Houses"},
 {"house_1s_4r_c","objects/manmade/structures/living/houses/house_1s_4r_c.cgf",0,"Houses"},
 {"house_1s_4r_d","objects/manmade/structures/living/houses/house_1s_4r_d.cgf",0,"Houses"},
 {"house_1s_4r_d_mirrored","objects/manmade/structures/living/houses/house_1s_4r_d_mirrored.cgf",0,"Houses"},
 {"house_2s_5r_a","objects/manmade/structures/living/houses/house_2s_5r_a.cgf",0,"Houses"},
 {"house_2s_5r_d","objects/manmade/structures/living/houses/house_2s_5r_d.cgf",0,"Houses"},
 {"fence_4rod_01","objects/manmade/structures/logistical/fences/fence_4rod_01.cgf",0,"Fences"},
 {"fence_4rod_02","objects/manmade/structures/logistical/fences/fence_4rod_02.cgf",0,"Fences"},
 {"fence_4rod_03","objects/manmade/structures/logistical/fences/fence_4rod_03.cgf",0,"Fences"},
 {"fence_4rod_beam","objects/manmade/structures/logistical/fences/fence_4rod_beam.cgf",0,"Fences"},
 {"fence_4rod_end","objects/manmade/structures/logistical/fences/fence_4rod_end.cgf",0,"Fences"},
 {"fence_4rod_gate_01","objects/manmade/structures/logistical/fences/fence_4rod_gate_01.cgf",0,"Fences"},
 {"fence_4rod_gate_02","objects/manmade/structures/logistical/fences/fence_4rod_gate_02.cgf",0,"Fences"},
 {"fence_beams_a_fancy","objects/manmade/structures/logistical/fences/fence_beams_a_fancy.cgf",0,"Fences"},
 {"fence_beams_a_fancy_sandstone","objects/manmade/structures/logistical/fences/fence_beams_a_fancy_sandstone.cgf",0,"Fences"},
 {"fence_beams_a_shabby","objects/manmade/structures/logistical/fences/fence_beams_a_shabby.cgf",0,"Fences"},
 {"fence_beams_b_fancy","objects/manmade/structures/logistical/fences/fence_beams_b_fancy.cgf",0,"Fences"},
 {"fence_beams_b_shabby","objects/manmade/structures/logistical/fences/fence_beams_b_shabby.cgf",0,"Fences"},
 {"fence_beams_c_fancy","objects/manmade/structures/logistical/fences/fence_beams_c_fancy.cgf",0,"Fences"},
 {"fence_beams_c_shabby","objects/manmade/structures/logistical/fences/fence_beams_c_shabby.cgf",0,"Fences"},
 {"fence_beams_corner_fancy","objects/manmade/structures/logistical/fences/fence_beams_corner_fancy.cgf",0,"Fences"},
 {"fence_beams_corner_shabby","objects/manmade/structures/logistical/fences/fence_beams_corner_shabby.cgf",0,"Fences"},
 {"fence_beams_roof","objects/manmade/structures/logistical/fences/fence_beams_roof.cgf",0,"Fences"},
 {"fence_crisscross_a","objects/manmade/structures/logistical/fences/fence_crisscross_a.cgf",0,"Fences"},
 {"fence_crisscross_b","objects/manmade/structures/logistical/fences/fence_crisscross_b.cgf",0,"Fences"},
 {"fence_crisscross_end","objects/manmade/structures/logistical/fences/fence_crisscross_end.cgf",0,"Fences"},
 {"fence_crisscross_gate","objects/manmade/structures/logistical/fences/fence_crisscross_gate.cgf",0,"Fences"},
 {"fence_planks_a_01","objects/manmade/structures/logistical/fences/fence_planks_a_01.cgf",0,"Fences"},
 {"fence_planks_a_02","objects/manmade/structures/logistical/fences/fence_planks_a_02.cgf",0,"Fences"},
 {"fence_planks_a_03","objects/manmade/structures/logistical/fences/fence_planks_a_03.cgf",0,"Fences"},
 {"fence_planks_a_04","objects/manmade/structures/logistical/fences/fence_planks_a_04.cgf",0,"Fences"},
 {"fence_planks_a_05","objects/manmade/structures/logistical/fences/fence_planks_a_05.cgf",0,"Fences"},
 {"fence_planks_a_06","objects/manmade/structures/logistical/fences/fence_planks_a_06.cgf",0,"Fences"},
 {"fence_planks_a_07","objects/manmade/structures/logistical/fences/fence_planks_a_07.cgf",0,"Fences"},
 {"fence_planks_a_08","objects/manmade/structures/logistical/fences/fence_planks_a_08.cgf",0,"Fences"},
 {"fence_planks_a_09","objects/manmade/structures/logistical/fences/fence_planks_a_09.cgf",0,"Fences"},
 {"fence_planks_a_10","objects/manmade/structures/logistical/fences/fence_planks_a_10.cgf",0,"Fences"},
 {"fence_planks_a_end","objects/manmade/structures/logistical/fences/fence_planks_a_end.cgf",0,"Fences"},
 {"fence_planks_a_gate","objects/manmade/structures/logistical/fences/fence_planks_a_gate.cgf",0,"Fences"},
 {"fence_planks_a_gate_flipped","objects/manmade/structures/logistical/fences/fence_planks_a_gate_flipped.cgf",0,"Fences"},
 {"fence_polish_a_01","objects/manmade/structures/logistical/fences/fence_polish_a_01.cgf",0,"Fences"},
 {"fence_polish_a_02","objects/manmade/structures/logistical/fences/fence_polish_a_02.cgf",0,"Fences"},
 {"fence_polish_a_03","objects/manmade/structures/logistical/fences/fence_polish_a_03.cgf",0,"Fences"},
 {"fence_polish_a_04","objects/manmade/structures/logistical/fences/fence_polish_a_04.cgf",0,"Fences"},
 {"fence_polish_a_end","objects/manmade/structures/logistical/fences/fence_polish_a_end.cgf",0,"Fences"},
 {"fence_polish_a_long","objects/manmade/structures/logistical/fences/fence_polish_a_long.cgf",0,"Fences"},
 {"fence_polish_a_nosticks","objects/manmade/structures/logistical/fences/fence_polish_a_nosticks.cgf",0,"Fences"},
 {"fence_polish_a_nosticks_b","objects/manmade/structures/logistical/fences/fence_polish_a_nosticks_b.cgf",0,"Fences"},
 {"fence_polish_a_nosticks_c","objects/manmade/structures/logistical/fences/fence_polish_a_nosticks_c.cgf",0,"Fences"},
 {"fence_polish_tall_1","objects/manmade/structures/logistical/fences/fence_polish_tall_1.cgf",0,"Fences"},
 {"fence_polish_tall_2","objects/manmade/structures/logistical/fences/fence_polish_tall_2.cgf",0,"Fences"},
 {"fence_polish_tall_3","objects/manmade/structures/logistical/fences/fence_polish_tall_3.cgf",0,"Fences"},
 {"fence_rural_a","objects/manmade/structures/logistical/fences/fence_rural_a.cgf",0,"Fences"},
 {"fence_rural_b","objects/manmade/structures/logistical/fences/fence_rural_b.cgf",0,"Fences"},
 {"fence_rural_c","objects/manmade/structures/logistical/fences/fence_rural_c.cgf",0,"Fences"},
 {"fence_rural_plank_a","objects/manmade/structures/logistical/fences/fence_rural_plank_a.cgf",0,"Fences"},
 {"fence_rural_post_a","objects/manmade/structures/logistical/fences/fence_rural_post_a.cgf",0,"Fences"},
 {"fence_rural_post_b","objects/manmade/structures/logistical/fences/fence_rural_post_b.cgf",0,"Fences"},
 {"fence_sticks_a_01","objects/manmade/structures/logistical/fences/fence_sticks_a_01.cgf",0,"Fences"},
 {"fence_sticks_a_02","objects/manmade/structures/logistical/fences/fence_sticks_a_02.cgf",0,"Fences"},
 {"fence_sticks_a_03","objects/manmade/structures/logistical/fences/fence_sticks_a_03.cgf",0,"Fences"},
 {"fence_sticks_a_04","objects/manmade/structures/logistical/fences/fence_sticks_a_04.cgf",0,"Fences"},
 {"fence_sticks_a_05","objects/manmade/structures/logistical/fences/fence_sticks_a_05.cgf",0,"Fences"},
 {"fence_sticks_a_06","objects/manmade/structures/logistical/fences/fence_sticks_a_06.cgf",0,"Fences"},
 {"fence_sticks_a_07","objects/manmade/structures/logistical/fences/fence_sticks_a_07.cgf",0,"Fences"},
 {"fence_sticks_a_08","objects/manmade/structures/logistical/fences/fence_sticks_a_08.cgf",0,"Fences"},
 {"fence_sticks_b_01","objects/manmade/structures/logistical/fences/fence_sticks_b_01.cgf",0,"Fences"},
 {"fence_sticks_b_02","objects/manmade/structures/logistical/fences/fence_sticks_b_02.cgf",0,"Fences"},
 {"fence_sticks_b_03","objects/manmade/structures/logistical/fences/fence_sticks_b_03.cgf",0,"Fences"},
 {"fence_sticks_c_01","objects/manmade/structures/logistical/fences/fence_sticks_c_01.cgf",0,"Fences"},
 {"fence_sticks_c_02","objects/manmade/structures/logistical/fences/fence_sticks_c_02.cgf",0,"Fences"},
 {"fence_sticks_c_03","objects/manmade/structures/logistical/fences/fence_sticks_c_03.cgf",0,"Fences"},
 {"fence_sticks_c_04","objects/manmade/structures/logistical/fences/fence_sticks_c_04.cgf",0,"Fences"},
 {"fence_sticks_c_05","objects/manmade/structures/logistical/fences/fence_sticks_c_05.cgf",0,"Fences"},
 {"fence_sticks_c_06","objects/manmade/structures/logistical/fences/fence_sticks_c_06.cgf",0,"Fences"},
 {"fence_sticks_c_07","objects/manmade/structures/logistical/fences/fence_sticks_c_07.cgf",0,"Fences"},
 {"fence_sticks_c_end","objects/manmade/structures/logistical/fences/fence_sticks_c_end.cgf",0,"Fences"},
 {"fence_sticks_c_gate","objects/manmade/structures/logistical/fences/fence_sticks_c_gate.cgf",0,"Fences"},
 {"fence_sticks_c_gatepost","objects/manmade/structures/logistical/fences/fence_sticks_c_gatepost.cgf",0,"Fences"},
 {"fence_sticks_d_01","objects/manmade/structures/logistical/fences/fence_sticks_d_01.cgf",0,"Fences"},
 {"fence_sticks_d_02","objects/manmade/structures/logistical/fences/fence_sticks_d_02.cgf",0,"Fences"},
 {"fence_sticks_d_03","objects/manmade/structures/logistical/fences/fence_sticks_d_03.cgf",0,"Fences"},
 {"fence_sticks_d_end","objects/manmade/structures/logistical/fences/fence_sticks_d_end.cgf",0,"Fences"},
 {"fence_sticks_d_gate_01","objects/manmade/structures/logistical/fences/fence_sticks_d_gate_01.cgf",0,"Fences"},
 {"fence_sticks_d_gate_02","objects/manmade/structures/logistical/fences/fence_sticks_d_gate_02.cgf",0,"Fences"},
 {"fence_stone_a_01","objects/manmade/structures/logistical/fences/fence_stone_a_01.cgf",0,"Fences"},
 {"fence_stone_a_02","objects/manmade/structures/logistical/fences/fence_stone_a_02.cgf",0,"Fences"},
 {"fence_stone_a_03","objects/manmade/structures/logistical/fences/fence_stone_a_03.cgf",0,"Fences"},
 {"fence_vitis_a","objects/manmade/structures/logistical/fences/fence_vitis_a.cgf",0,"Fences"},
 {"fence_vitis_b","objects/manmade/structures/logistical/fences/fence_vitis_b.cgf",0,"Fences"},
 {"stone_fence_16m","objects/manmade/structures/logistical/fences/stone_fence_16m.cgf",0,"Fences"},
 {"stone_fence_16m_bend","objects/manmade/structures/logistical/fences/stone_fence_16m_bend.cgf",0,"Fences"},
 {"stone_fence_16m_bend_noterrain","objects/manmade/structures/logistical/fences/stone_fence_16m_bend_noterrain.cgf",0,"Fences"},
 {"stone_fence_16m_noterrain","objects/manmade/structures/logistical/fences/stone_fence_16m_noterrain.cgf",0,"Fences"},
 {"stone_fence_16m_noterrain_b","objects/manmade/structures/logistical/fences/stone_fence_16m_noterrain_b.cgf",0,"Fences"},
 {"stone_fence_16m_noterrain_cropped","objects/manmade/structures/logistical/fences/stone_fence_16m_noterrain_cropped.cgf",0,"Fences"},
 {"stone_fence_5m","objects/manmade/structures/logistical/fences/stone_fence_5m.cgf",0,"Fences"},
 {"stone_fence_5m_b","objects/manmade/structures/logistical/fences/stone_fence_5m_b.cgf",0,"Fences"},
 {"stone_fence_5m_noterrain","objects/manmade/structures/logistical/fences/stone_fence_5m_noterrain.cgf",0,"Fences"},
 {"stone_fence_5m_noterrain_b","objects/manmade/structures/logistical/fences/stone_fence_5m_noterrain_b.cgf",0,"Fences"},
 {"stone_fence_5m_noterrain_cropped","objects/manmade/structures/logistical/fences/stone_fence_5m_noterrain_cropped.cgf",0,"Fences"},
 {"stone_fence_end_left","objects/manmade/structures/logistical/fences/stone_fence_end_left.cgf",0,"Fences"},
 {"stone_fence_end_left_noterrain","objects/manmade/structures/logistical/fences/stone_fence_end_left_noterrain.cgf",0,"Fences"},
 {"stone_fence_end_right","objects/manmade/structures/logistical/fences/stone_fence_end_right.cgf",0,"Fences"},
 {"stone_fence_pillar","objects/manmade/structures/logistical/fences/stone_fence_pillar.cgf",0,"Fences"},
 {"stone_fence_pillar_b","objects/manmade/structures/logistical/fences/stone_fence_pillar_b.cgf",0,"Fences"},
 {"gate_beams_a","objects/manmade/structures/logistical/gate/gate_beams_a.cgf",0,"Fences"},
 {"gate_beams_a_door_left","objects/manmade/structures/logistical/gate/gate_beams_a_door_left.cgf",0,"Fences"},
 {"gate_beams_a_door_right","objects/manmade/structures/logistical/gate/gate_beams_a_door_right.cgf",0,"Fences"},
 {"gate_plaster_a","objects/manmade/structures/logistical/gate/gate_plaster_a.cgf",0,"Fences"},
 {"gate_plaster_b","objects/manmade/structures/logistical/gate/gate_plaster_b.cgf",0,"Fences"},
 {"gate_wooden_a","objects/manmade/structures/logistical/gate/gate_wooden_a.cgf",0,"Fences"},
 {"gate_wooden_b","objects/manmade/structures/logistical/gate/gate_wooden_b.cgf",0,"Fences"},
 {"gate_wooden_c","objects/manmade/structures/logistical/gate/gate_wooden_c.cgf",0,"Fences"},
 {"gate_wooden_d","objects/manmade/structures/logistical/gate/gate_wooden_d.cgf",0,"Fences"},
 {"gate_wooden_d_closed","objects/manmade/structures/logistical/gate/gate_wooden_d_closed.cgf",0,"Fences"},
 {"gate_wooden_d_portal","objects/manmade/structures/logistical/gate/gate_wooden_d_portal.cgf",0,"Fences"},
 {"gate_wooden_d_wing_left","objects/manmade/structures/logistical/gate/gate_wooden_d_wing_left.cgf",0,"Fences"},
 {"gate_wooden_d_wing_right","objects/manmade/structures/logistical/gate/gate_wooden_d_wing_right.cgf",0,"Fences"},
 {"gate_wooden_e","objects/manmade/structures/logistical/gate/gate_wooden_e.cgf",0,"Fences"},
 {"horse_racing_gate","objects/manmade/structures/logistical/gate/horse_racing/horse_racing_gate.cgf",0,"Fences"},
 {"gate_jewish_left","objects/manmade/structures/logistical/gate/unique/gate_jewish_left.cgf",0,"Fences"},
 {"gate_jewish_left_b","objects/manmade/structures/logistical/gate/unique/gate_jewish_left_b.cgf",0,"Fences"},
 {"gate_jewish_right","objects/manmade/structures/logistical/gate/unique/gate_jewish_right.cgf",0,"Fences"},
 {"gate_jewish_right_b","objects/manmade/structures/logistical/gate/unique/gate_jewish_right_b.cgf",0,"Fences"},
 {"gate_zidovska_05","objects/manmade/structures/logistical/gate/unique/gate_zidovska_05.cgf",0,"Fences"},
 {"well_crane_a","objects/manmade/structures/industrial/waterworks/wells/well_crane_a.cgf",0,"Wells"},
 {"well_crane_b","objects/manmade/structures/industrial/waterworks/wells/well_crane_b.cgf",0,"Wells"},
 {"well_wooden","objects/manmade/structures/industrial/waterworks/wells/well_wooden.cgf",0,"Wells"},
 {"barrel_a_interactive","objects/manmade/common_furniture/barrels/barrel_a_interactive.cgf",0,"Furniture"},
 {"barrel_a_opened","objects/manmade/common_furniture/barrels/barrel_a_opened.cgf",0,"Furniture"},
 {"barrel_b","objects/manmade/common_furniture/barrels/barrel_b.cgf",0,"Furniture"},
 {"barrel_b_interactive","objects/manmade/common_furniture/barrels/barrel_b_interactive.cgf",0,"Furniture"},
 {"barrel_b_opened","objects/manmade/common_furniture/barrels/barrel_b_opened.cgf",0,"Furniture"},
 {"barrel_beer","objects/manmade/common_furniture/barrels/barrel_beer.cgf",0,"Furniture"},
 {"barrel_c","objects/manmade/common_furniture/barrels/barrel_c.cgf",0,"Furniture"},
 {"barrel_c_interactive","objects/manmade/common_furniture/barrels/barrel_c_interactive.cgf",0,"Furniture"},
 {"barrel_opening","objects/manmade/common_furniture/barrels/barrel_opening.cgf",0,"Furniture"},
 {"barrel_opening_lid","objects/manmade/common_furniture/barrels/barrel_opening_lid.cgf",0,"Furniture"},
 {"barrel_opening_lid_cin","objects/manmade/common_furniture/barrels/barrel_opening_lid_cin.cgf",0,"Furniture"},
 {"barrel_small_spigot","objects/manmade/common_furniture/barrels/barrel_small_spigot.cgf",0,"Furniture"},
 {"barrel_small_spigot_plug","objects/manmade/common_furniture/barrels/barrel_small_spigot_plug.cgf",0,"Furniture"},
 {"barrel_small_spigot_stand","objects/manmade/common_furniture/barrels/barrel_small_spigot_stand.cgf",0,"Furniture"},
 {"barrel_tap","objects/manmade/common_furniture/barrels/barrel_tap.cgf",0,"Furniture"},
 {"basket_a","objects/manmade/common_furniture/baskets/basket_a.cgf",0,"Furniture"},
 {"basket_b","objects/manmade/common_furniture/baskets/basket_b.cgf",0,"Furniture"},
 {"basket_b_apples","objects/manmade/common_furniture/baskets/basket_b_apples.cgf",0,"Furniture"},
 {"basket_b_bread","objects/manmade/common_furniture/baskets/basket_b_bread.cgf",0,"Furniture"},
 {"basket_b_coal","objects/manmade/common_furniture/baskets/basket_b_coal.cgf",0,"Furniture"},
 {"basket_b_hay","objects/manmade/common_furniture/baskets/basket_b_hay.cgf",0,"Furniture"},
 {"basket_b_stones","objects/manmade/common_furniture/baskets/basket_b_stones.cgf",0,"Furniture"},
 {"basket_c","objects/manmade/common_furniture/baskets/basket_c.cgf",0,"Furniture"},
 {"basket_cloth","objects/manmade/common_furniture/baskets/basket_cloth.cgf",0,"Furniture"},
 {"basket_d","objects/manmade/common_furniture/baskets/basket_d.cgf",0,"Furniture"},
 {"basket_eggs","objects/manmade/common_furniture/baskets/basket_eggs.cgf",0,"Furniture"},
 {"basket_laundry","objects/manmade/common_furniture/baskets/basket_laundry.cgf",0,"Furniture"},
 {"basket_rectangular_a","objects/manmade/common_furniture/baskets/basket_rectangular_a.cgf",0,"Furniture"},
 {"basket_rectangular_b","objects/manmade/common_furniture/baskets/basket_rectangular_b.cgf",0,"Furniture"},
 {"basket_small_unfinished","objects/manmade/common_furniture/baskets/basket_small_unfinished.cgf",0,"Furniture"},
 {"basket_unfinished_a","objects/manmade/common_furniture/baskets/basket_unfinished_a.cgf",0,"Furniture"},
 {"basket_with_lid_a","objects/manmade/common_furniture/baskets/basket_with_lid_a.cgf",0,"Furniture"},
 {"bed_warmer_fancy","objects/manmade/common_furniture/beds/bed_warmer_fancy.cgf",0,"Furniture"},
 {"cradle","objects/manmade/common_furniture/beds/cradle/cradle.cgf",0,"Furniture"},
 {"bed_double_fancy_a","objects/manmade/common_furniture/beds/high/bed_double_fancy_a.cgf",0,"Furniture"},
 {"bed_double_royal_a","objects/manmade/common_furniture/beds/high/bed_double_royal_a.cgf",0,"Furniture"},
 {"bed_double_royal_a_blue","objects/manmade/common_furniture/beds/high/bed_double_royal_a_blue.cgf",0,"Furniture"},
 {"bed_double_royal_a_emerald","objects/manmade/common_furniture/beds/high/bed_double_royal_a_emerald.cgf",0,"Furniture"},
 {"bed_double_royal_a_golden","objects/manmade/common_furniture/beds/high/bed_double_royal_a_golden.cgf",0,"Furniture"},
 {"bed_double_royal_a_light","objects/manmade/common_furniture/beds/high/bed_double_royal_a_light.cgf",0,"Furniture"},
 {"bed_double_royal_c","objects/manmade/common_furniture/beds/high/bed_double_royal_c.cgf",0,"Furniture"},
 {"bed_double_rustic_a","objects/manmade/common_furniture/beds/high/bed_double_rustic_a.cgf",0,"Furniture"},
 {"bed_double_rustic_b","objects/manmade/common_furniture/beds/high/bed_double_rustic_b.cgf",0,"Furniture"},
 {"bed_fancy_a","objects/manmade/common_furniture/beds/high/bed_fancy_a.cgf",0,"Furniture"},
 {"bed_fancy_a_s56_no_pillow","objects/manmade/common_furniture/beds/high/bed_fancy_a_s56_no_pillow.cgf",0,"Furniture"},
 {"bed_fancy_b","objects/manmade/common_furniture/beds/high/bed_fancy_b.cgf",0,"Furniture"},
 {"bed_fancy_c","objects/manmade/common_furniture/beds/high/bed_fancy_c.cgf",0,"Furniture"},
 {"bed_fancy_high_a","objects/manmade/common_furniture/beds/high/bed_fancy_high_a.cgf",0,"Furniture"},
 {"bed_fancy_high_a_low_pillow","objects/manmade/common_furniture/beds/high/bed_fancy_high_a_low_pillow.cgf",0,"Furniture"},
 {"bed_prison_a","objects/manmade/common_furniture/beds/high/bed_prison_a.cgf",0,"Furniture"},
 {"bed_prison_b","objects/manmade/common_furniture/beds/high/bed_prison_b.cgf",0,"Furniture"},
 {"bed_royal_a","objects/manmade/common_furniture/beds/high/bed_royal_a.cgf",0,"Furniture"},
 {"bed_royal_a_blue","objects/manmade/common_furniture/beds/high/bed_royal_a_blue.cgf",0,"Furniture"},
 {"bed_royal_a_emerald","objects/manmade/common_furniture/beds/high/bed_royal_a_emerald.cgf",0,"Furniture"},
 {"bed_royal_a_golden","objects/manmade/common_furniture/beds/high/bed_royal_a_golden.cgf",0,"Furniture"},
 {"bed_royal_a_light","objects/manmade/common_furniture/beds/high/bed_royal_a_light.cgf",0,"Furniture"},
 {"bed_royal_b","objects/manmade/common_furniture/beds/high/bed_royal_b.cgf",0,"Furniture"},
 {"bed_royal_b_blue","objects/manmade/common_furniture/beds/high/bed_royal_b_blue.cgf",0,"Furniture"},
 {"bed_royal_b_blue_mirrored","objects/manmade/common_furniture/beds/high/bed_royal_b_blue_mirrored.cgf",0,"Furniture"},
 {"bed_royal_b_emerald","objects/manmade/common_furniture/beds/high/bed_royal_b_emerald.cgf",0,"Furniture"},
 {"bed_royal_b_emerald_mirrored","objects/manmade/common_furniture/beds/high/bed_royal_b_emerald_mirrored.cgf",0,"Furniture"},
 {"bed_royal_b_golden","objects/manmade/common_furniture/beds/high/bed_royal_b_golden.cgf",0,"Furniture"},
 {"bed_royal_b_golden_mirrored","objects/manmade/common_furniture/beds/high/bed_royal_b_golden_mirrored.cgf",0,"Furniture"},
 {"bed_royal_b_light","objects/manmade/common_furniture/beds/high/bed_royal_b_light.cgf",0,"Furniture"},
 {"bed_royal_b_light_mirrored","objects/manmade/common_furniture/beds/high/bed_royal_b_light_mirrored.cgf",0,"Furniture"},
 {"bed_royal_b_mirrored","objects/manmade/common_furniture/beds/high/bed_royal_b_mirrored.cgf",0,"Furniture"},
 {"bed_royal_c","objects/manmade/common_furniture/beds/high/bed_royal_c.cgf",0,"Furniture"},
 {"bed_royal_c_220","objects/manmade/common_furniture/beds/high/bed_royal_c_220.cgf",0,"Furniture"},
 {"bed_royal_c_220_golden","objects/manmade/common_furniture/beds/high/bed_royal_c_220_golden.cgf",0,"Furniture"},
 {"bed_royal_c_220_green","objects/manmade/common_furniture/beds/high/bed_royal_c_220_green.cgf",0,"Furniture"},
 {"bed_royal_c_220_orange","objects/manmade/common_furniture/beds/high/bed_royal_c_220_orange.cgf",0,"Furniture"},
 {"bed_royal_c_golden","objects/manmade/common_furniture/beds/high/bed_royal_c_golden.cgf",0,"Furniture"},
 {"bed_royal_c_green","objects/manmade/common_furniture/beds/high/bed_royal_c_green.cgf",0,"Furniture"},
 {"bed_royal_c_mirrored","objects/manmade/common_furniture/beds/high/bed_royal_c_mirrored.cgf",0,"Furniture"},
 {"bed_royal_c_mirrored_golden","objects/manmade/common_furniture/beds/high/bed_royal_c_mirrored_golden.cgf",0,"Furniture"},
 {"bed_royal_c_mirrored_green","objects/manmade/common_furniture/beds/high/bed_royal_c_mirrored_green.cgf",0,"Furniture"},
 {"bed_royal_c_mirrored_orange","objects/manmade/common_furniture/beds/high/bed_royal_c_mirrored_orange.cgf",0,"Furniture"},
 {"bed_royal_c_orange","objects/manmade/common_furniture/beds/high/bed_royal_c_orange.cgf",0,"Furniture"},
 {"bed_rustic_a","objects/manmade/common_furniture/beds/high/bed_rustic_a.cgf",0,"Furniture"},
 {"bed_rustic_b","objects/manmade/common_furniture/beds/high/bed_rustic_b.cgf",0,"Furniture"},
 {"bed_rustic_b_no_mattress_a","objects/manmade/common_furniture/beds/high/bed_rustic_b_no_mattress_a.cgf",0,"Furniture"},
 {"bed_rustic_b_no_mattress_b","objects/manmade/common_furniture/beds/high/bed_rustic_b_no_mattress_b.cgf",0,"Furniture"},
 {"bed_rustic_c","objects/manmade/common_furniture/beds/high/bed_rustic_c.cgf",0,"Furniture"},
 {"bed_rustic_d","objects/manmade/common_furniture/beds/high/bed_rustic_d.cgf",0,"Furniture"},
 {"bed_rustic_d_no_pillow","objects/manmade/common_furniture/beds/high/bed_rustic_d_no_pillow.cgf",0,"Furniture"},
 {"bed_rustic_f","objects/manmade/common_furniture/beds/high/bed_rustic_f.cgf",0,"Furniture"},
 {"bed_shabby_a","objects/manmade/common_furniture/beds/high/bed_shabby_a.cgf",0,"Furniture"},
 {"bed_makeshift_a","objects/manmade/common_furniture/beds/low/bed_makeshift_a.cgf",0,"Furniture"},
 {"bed_makeshift_b","objects/manmade/common_furniture/beds/low/bed_makeshift_b.cgf",0,"Furniture"},
 {"bed_makeshift_c","objects/manmade/common_furniture/beds/low/bed_makeshift_c.cgf",0,"Furniture"},
 {"bed_shabby_b","objects/manmade/common_furniture/beds/low/bed_shabby_b.cgf",0,"Furniture"},
 {"cloth_bed_makeshift","objects/manmade/common_furniture/beds/low/cloth_bed_makeshift.cgf",0,"Furniture"},
 {"bench_fancy_d_scrolls","objects/manmade/common_furniture/benches/high/bench_fancy_d_scrolls.cgf",0,"Furniture"},
 {"bench_royal_a","objects/manmade/common_furniture/benches/high/bench_royal_a.cgf",0,"Furniture"},
 {"bench_shabby_b","objects/manmade/common_furniture/benches/high/bench_shabby_b.cgf",0,"Furniture"},
 {"bench_log_a","objects/manmade/common_furniture/benches/low/bench_log_a.cgf",0,"Furniture"},
 {"bench_log_b","objects/manmade/common_furniture/benches/low/bench_log_b.cgf",0,"Furniture"},
 {"bench_rustic_210_a","objects/manmade/common_furniture/benches/low/bench_rustic_210_a.cgf",0,"Furniture"},
 {"bench_shabby_a","objects/manmade/common_furniture/benches/low/bench_shabby_a.cgf",0,"Furniture"},
 {"bench_shabby_c","objects/manmade/common_furniture/benches/low/bench_shabby_c.cgf",0,"Furniture"},
 {"bench_shabby_d","objects/manmade/common_furniture/benches/low/bench_shabby_d.cgf",0,"Furniture"},
 {"benches_fancy_a_140","objects/manmade/common_furniture/benches/low/benches_fancy_a_140.cgf",0,"Furniture"},
 {"benches_fancy_a_210","objects/manmade/common_furniture/benches/low/benches_fancy_a_210.cgf",0,"Furniture"},
 {"bucket_a_a","objects/manmade/common_furniture/bucket/bucket_a_a.cgf",0,"Furniture"},
 {"bucket_a_a_pig_food","objects/manmade/common_furniture/bucket/bucket_a_a_pig_food.cgf",0,"Furniture"},
 {"bucket_a_a_water","objects/manmade/common_furniture/bucket/bucket_a_a_water.cgf",0,"Furniture"},
 {"bucket_a_b","objects/manmade/common_furniture/bucket/bucket_a_b.cgf",0,"Furniture"},
 {"bucket_a_c","objects/manmade/common_furniture/bucket/bucket_a_c.cgf",0,"Furniture"},
 {"bucket_a_milk","objects/manmade/common_furniture/bucket/bucket_a_milk.cgf",0,"Furniture"},
 {"bucket_a_milk_full","objects/manmade/common_furniture/bucket/bucket_a_milk_full.cgf",0,"Furniture"},
 {"bucket_b","objects/manmade/common_furniture/bucket/bucket_b.cgf",0,"Furniture"},
 {"cabinet_fancy_a","objects/manmade/common_furniture/cabinets/cabinet_fancy_a.cgf",0,"Furniture"},
 {"cabinet_fancy_b","objects/manmade/common_furniture/cabinets/cabinet_fancy_b.cgf",0,"Furniture"},
 {"cabinet_fancy_c","objects/manmade/common_furniture/cabinets/cabinet_fancy_c.cgf",0,"Furniture"},
 {"cabinet_fancy_d","objects/manmade/common_furniture/cabinets/cabinet_fancy_d.cgf",0,"Furniture"},
 {"cabinet_fancy_d_wide","objects/manmade/common_furniture/cabinets/cabinet_fancy_d_wide.cgf",0,"Furniture"},
 {"cabinet_fancy_f","objects/manmade/common_furniture/cabinets/cabinet_fancy_f.cgf",0,"Furniture"},
 {"cabinet_fancy_g","objects/manmade/common_furniture/cabinets/cabinet_fancy_g.cgf",0,"Furniture"},
 {"cabinet_hanging_a","objects/manmade/common_furniture/cabinets/cabinet_hanging_a.cgf",0,"Furniture"},
 {"cabinet_rustic_a","objects/manmade/common_furniture/cabinets/cabinet_rustic_a.cgf",0,"Furniture"},
 {"cabinet_rustic_b","objects/manmade/common_furniture/cabinets/cabinet_rustic_b.cgf",0,"Furniture"},
 {"cabinet_rustic_c","objects/manmade/common_furniture/cabinets/cabinet_rustic_c.cgf",0,"Furniture"},
 {"cabinet_rustic_d","objects/manmade/common_furniture/cabinets/cabinet_rustic_d.cgf",0,"Furniture"},
 {"cabinet_rustic_e_heart","objects/manmade/common_furniture/cabinets/cabinet_rustic_e_heart.cgf",0,"Furniture"},
 {"cabinet_rustic_f","objects/manmade/common_furniture/cabinets/cabinet_rustic_f.cgf",0,"Furniture"},
 {"cage_a","objects/manmade/common_furniture/cages/cage_a.cgf",0,"Furniture"},
 {"cage_b","objects/manmade/common_furniture/cages/cage_b.cgf",0,"Furniture"},
 {"cage_c","objects/manmade/common_furniture/cages/cage_c.cgf",0,"Furniture"},
 {"cage_d","objects/manmade/common_furniture/cages/cage_d.cgf",0,"Furniture"},
 {"carpet_a","objects/manmade/common_furniture/carpets/carpet_a.cgf",0,"Furniture"},
 {"carpet_b","objects/manmade/common_furniture/carpets/carpet_b.cgf",0,"Furniture"},
 {"carpet_c","objects/manmade/common_furniture/carpets/carpet_c.cgf",0,"Furniture"},
 {"chair_fancy","objects/manmade/common_furniture/chairs/high/chair_fancy.cgf",0,"Furniture"},
 {"chair_fancy_a","objects/manmade/common_furniture/chairs/high/chair_fancy_a.cgf",0,"Furniture"},
 {"chair_fancy_a_pillow_g","objects/manmade/common_furniture/chairs/high/chair_fancy_a_pillow_g.cgf",0,"Furniture"},
 {"chair_fancy_c_dots","objects/manmade/common_furniture/chairs/high/chair_fancy_c_dots.cgf",0,"Furniture"},
 {"chair_fancy_d_scrolls","objects/manmade/common_furniture/chairs/high/chair_fancy_d_scrolls.cgf",0,"Furniture"},
 {"chair_royal_a","objects/manmade/common_furniture/chairs/high/chair_royal_a.cgf",0,"Furniture"},
 {"chair_rustic_b","objects/manmade/common_furniture/chairs/high/chair_rustic_b.cgf",0,"Furniture"},
 {"chair_rustic_c","objects/manmade/common_furniture/chairs/high/chair_rustic_c.cgf",0,"Furniture"},
 {"chair_shabby_a","objects/manmade/common_furniture/chairs/high/chair_shabby_a.cgf",0,"Furniture"},
 {"sigismund_throne","objects/manmade/common_furniture/chairs/high/sigismund_throne.cgf",0,"Furniture"},
 {"chair_fancy_b","objects/manmade/common_furniture/chairs/low/chair_fancy_b.cgf",0,"Furniture"},
 {"chair_rustic_a","objects/manmade/common_furniture/chairs/low/chair_rustic_a.cgf",0,"Furniture"},
 {"chair_shabby_b","objects/manmade/common_furniture/chairs/low/chair_shabby_b.cgf",0,"Furniture"},
 {"chair_trunk","objects/manmade/common_furniture/chairs/low/chair_trunk.cgf",0,"Furniture"},
 {"chair_trunk_b","objects/manmade/common_furniture/chairs/low/chair_trunk_b.cgf",0,"Furniture"},
 {"chair_trunk_c","objects/manmade/common_furniture/chairs/low/chair_trunk_c.cgf",0,"Furniture"},
 {"chair_trunk_execution","objects/manmade/common_furniture/chairs/low/chair_trunk_execution.cgf",0,"Furniture"},
 {"chest_fancy_d_big","objects/manmade/common_furniture/chests/chest_fancy_d_big.cgf",0,"Furniture"},
 {"treasure_chest","objects/manmade/common_furniture/chests/treasure_chest.cgf",0,"Furniture"},
 {"treasure_chest_open","objects/manmade/common_furniture/chests/treasure_chest_open.cgf",0,"Furniture"},
 {"crate_box_a","objects/manmade/common_furniture/crates/crate_box_a.cgf",0,"Furniture"},
 {"crate_box_a_lid","objects/manmade/common_furniture/crates/crate_box_a_lid.cgf",0,"Furniture"},
 {"crate_box_b","objects/manmade/common_furniture/crates/crate_box_b.cgf",0,"Furniture"},
 {"crate_box_c","objects/manmade/common_furniture/crates/crate_box_c.cgf",0,"Furniture"},
 {"crate_fabric","objects/manmade/common_furniture/crates/crate_fabric.cgf",0,"Furniture"},
 {"crate_long","objects/manmade/common_furniture/crates/crate_long.cgf",0,"Furniture"},
 {"crate_low_a","objects/manmade/common_furniture/crates/crate_low_a.cgf",0,"Furniture"},
 {"crate_low_b","objects/manmade/common_furniture/crates/crate_low_b.cgf",0,"Furniture"},
 {"crate_short","objects/manmade/common_furniture/crates/crate_short.cgf",0,"Furniture"},
 {"crate_short_for_silver","objects/manmade/common_furniture/crates/crate_short_for_silver.cgf",0,"Furniture"},
 {"crate_short_for_silver_opened","objects/manmade/common_furniture/crates/crate_short_for_silver_opened.cgf",0,"Furniture"},
 {"crate_short_for_silver_opened_full_a","objects/manmade/common_furniture/crates/crate_short_for_silver_opened_full_a.cgf",0,"Furniture"},
 {"crate_short_lid","objects/manmade/common_furniture/crates/crate_short_lid.cgf",0,"Furniture"},
 {"crate_small","objects/manmade/common_furniture/crates/crate_small.cgf",0,"Furniture"},
 {"crate_wide","objects/manmade/common_furniture/crates/crate_wide.cgf",0,"Furniture"},
 {"dressing_screen_a","objects/manmade/common_furniture/dressing_screens/dressing_screen_a.cgf",0,"Furniture"},
 {"dressing_screen_a_v2","objects/manmade/common_furniture/dressing_screens/dressing_screen_a_v2.cgf",0,"Furniture"},
 {"dressing_screen_b","objects/manmade/common_furniture/dressing_screens/dressing_screen_b.cgf",0,"Furniture"},
 {"dressing_screen_b_var1","objects/manmade/common_furniture/dressing_screens/dressing_screen_b_var1.cgf",0,"Furniture"},
 {"dressing_screen_b_var2","objects/manmade/common_furniture/dressing_screens/dressing_screen_b_var2.cgf",0,"Furniture"},
 {"fur_a","objects/manmade/common_furniture/furs/fur_a.cgf",0,"Furniture"},
 {"fur_a_benched","objects/manmade/common_furniture/furs/fur_a_benched.cgf",0,"Furniture"},
 {"fur_b","objects/manmade/common_furniture/furs/fur_b.cgf",0,"Furniture"},
 {"fur_b_benched","objects/manmade/common_furniture/furs/fur_b_benched.cgf",0,"Furniture"},
 {"fur_b_bended","objects/manmade/common_furniture/furs/fur_b_bended.cgf",0,"Furniture"},
 {"fur_boar","objects/manmade/common_furniture/furs/fur_boar.cgf",0,"Furniture"},
 {"fur_c","objects/manmade/common_furniture/furs/fur_c.cgf",0,"Furniture"},
 {"fur_c_benched","objects/manmade/common_furniture/furs/fur_c_benched.cgf",0,"Furniture"},
 {"fur_c_bended","objects/manmade/common_furniture/furs/fur_c_bended.cgf",0,"Furniture"},
 {"fur_cow","objects/manmade/common_furniture/furs/fur_cow.cgf",0,"Furniture"},
 {"fur_deer","objects/manmade/common_furniture/furs/fur_deer.cgf",0,"Furniture"},
 {"fur_deer_bed","objects/manmade/common_furniture/furs/fur_deer_bed.cgf",0,"Furniture"},
 {"fur_dog","objects/manmade/common_furniture/furs/fur_dog.cgf",0,"Furniture"},
 {"fur_hare","objects/manmade/common_furniture/furs/fur_hare.cgf",0,"Furniture"},
 {"fur_horse","objects/manmade/common_furniture/furs/fur_horse.cgf",0,"Furniture"},
 {"hanger_ceiling_a","objects/manmade/common_furniture/hangers/hanger_ceiling_a.cgf",0,"Furniture"},
 {"hanger_ceiling_b","objects/manmade/common_furniture/hangers/hanger_ceiling_b.cgf",0,"Furniture"},
 {"hanger_ceiling_c","objects/manmade/common_furniture/hangers/hanger_ceiling_c.cgf",0,"Furniture"},
 {"hanger_ceiling_d","objects/manmade/common_furniture/hangers/hanger_ceiling_d.cgf",0,"Furniture"},
 {"hanger_ceiling_d_rod","objects/manmade/common_furniture/hangers/hanger_ceiling_d_rod.cgf",0,"Furniture"},
 {"hanger_ceiling_e","objects/manmade/common_furniture/hangers/hanger_ceiling_e.cgf",0,"Furniture"},
 {"hanger_ceiling_f","objects/manmade/common_furniture/hangers/hanger_ceiling_f.cgf",0,"Furniture"},
 {"hanger_pots_a","objects/manmade/common_furniture/hangers/hanger_pots_a.cgf",0,"Furniture"},
 {"hanger_ring","objects/manmade/common_furniture/hangers/hanger_ring.cgf",0,"Furniture"},
 {"hanger_ring_for_rope","objects/manmade/common_furniture/hangers/hanger_ring_for_rope.cgf",0,"Furniture"},
 {"hanger_wall_a","objects/manmade/common_furniture/hangers/hanger_wall_a.cgf",0,"Furniture"},
 {"hanger_wall_c","objects/manmade/common_furniture/hangers/hanger_wall_c.cgf",0,"Furniture"},
 {"hanger_wall_d","objects/manmade/common_furniture/hangers/hanger_wall_d.cgf",0,"Furniture"},
 {"hanger_wall_e","objects/manmade/common_furniture/hangers/hanger_wall_e.cgf",0,"Furniture"},
 {"hanger_wall_hook","objects/manmade/common_furniture/hangers/hanger_wall_hook.cgf",0,"Furniture"},
 {"hanger_wall_hook_cramp","objects/manmade/common_furniture/hangers/hanger_wall_hook_cramp.cgf",0,"Furniture"},
 {"kneeler","objects/manmade/common_furniture/kneelers/kneeler.cgf",0,"Furniture"},
 {"pillow_a","objects/manmade/common_furniture/pillows/pillow_a.cgf",0,"Furniture"},
 {"pillow_b","objects/manmade/common_furniture/pillows/pillow_b.cgf",0,"Furniture"},
 {"pillow_c","objects/manmade/common_furniture/pillows/pillow_c.cgf",0,"Furniture"},
 {"pillow_d","objects/manmade/common_furniture/pillows/pillow_d.cgf",0,"Furniture"},
 {"pillow_e","objects/manmade/common_furniture/pillows/pillow_e.cgf",0,"Furniture"},
 {"pillow_f","objects/manmade/common_furniture/pillows/pillow_f.cgf",0,"Furniture"},
 {"pillow_g","objects/manmade/common_furniture/pillows/pillow_g.cgf",0,"Furniture"},
 {"platform_a","objects/manmade/common_furniture/platforms/platform_a.cgf",0,"Furniture"},
 {"platform_b","objects/manmade/common_furniture/platforms/platform_b.cgf",0,"Furniture"},
 {"pouch_fancy_pickable","objects/manmade/common_furniture/sacks/pouch_fancy_pickable.cgf",0,"Furniture"},
 {"sack_a","objects/manmade/common_furniture/sacks/sack_a.cgf",0,"Furniture"},
 {"sack_a_interactive","objects/manmade/common_furniture/sacks/sack_a_interactive.cgf",0,"Furniture"},
 {"sack_b","objects/manmade/common_furniture/sacks/sack_b.cgf",0,"Furniture"},
 {"sack_b_interactive","objects/manmade/common_furniture/sacks/sack_b_interactive.cgf",0,"Furniture"},
 {"sack_charcoal","objects/manmade/common_furniture/sacks/sack_charcoal.cgf",0,"Furniture"},
 {"sack_empty_a","objects/manmade/common_furniture/sacks/sack_empty_a.cgf",0,"Furniture"},
 {"sack_flour","objects/manmade/common_furniture/sacks/sack_flour.cgf",0,"Furniture"},
 {"sack_items","objects/manmade/common_furniture/sacks/sack_items/sack_items.cgf",0,"Furniture"},
 {"sack_items_anim","objects/manmade/common_furniture/sacks/sack_items/sack_items_anim.cgf",0,"Furniture"},
 {"sack_pig_feed","objects/manmade/common_furniture/sacks/sack_pig_feed.cgf",0,"Furniture"},
 {"sacks_stash_cart_01","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_cart_01.cgf",0,"Furniture"},
 {"sacks_stash_cart_02","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_cart_02.cgf",0,"Furniture"},
 {"sacks_stash_cart_03","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_cart_03.cgf",0,"Furniture"},
 {"sacks_stash_cart_04","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_cart_04.cgf",0,"Furniture"},
 {"sacks_stash_cart_05","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_cart_05.cgf",0,"Furniture"},
 {"sacks_stash_forest","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_forest.cgf",0,"Furniture"},
 {"sacks_stash_forest_01","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_forest_01.cgf",0,"Furniture"},
 {"sacks_stash_forest_02","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_forest_02.cgf",0,"Furniture"},
 {"sacks_stash_forest_03","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_forest_03.cgf",0,"Furniture"},
 {"sacks_stash_forest_04","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_forest_04.cgf",0,"Furniture"},
 {"sacks_stash_forest_05","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_forest_05.cgf",0,"Furniture"},
 {"sacks_stash_forest_06","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_forest_06.cgf",0,"Furniture"},
 {"sacks_stash_forest_07","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_forest_07.cgf",0,"Furniture"},
 {"sacks_stash_forest_08","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_forest_08.cgf",0,"Furniture"},
 {"sacks_stash_forest_09","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_forest_09.cgf",0,"Furniture"},
 {"sacks_stash_forest_10","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_forest_10.cgf",0,"Furniture"},
 {"sacks_stash_forest_11","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_forest_11.cgf",0,"Furniture"},
 {"sacks_stash_industrial","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_industrial.cgf",0,"Furniture"},
 {"sacks_stash_wagon_01","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_wagon_01.cgf",0,"Furniture"},
 {"sacks_stash_wagon_02","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_wagon_02.cgf",0,"Furniture"},
 {"sacks_stash_wagon_03","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_wagon_03.cgf",0,"Furniture"},
 {"sacks_stash_wagon_04","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_wagon_04.cgf",0,"Furniture"},
 {"sacks_stash_wagon_05","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_wagon_05.cgf",0,"Furniture"},
 {"sacks_stash_wagon_06","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_wagon_06.cgf",0,"Furniture"},
 {"sacks_stash_wagon_07","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_wagon_07.cgf",0,"Furniture"},
 {"sacks_stash_wagon_08","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_wagon_08.cgf",0,"Furniture"},
 {"sacks_stash_wagon_09","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_wagon_09.cgf",0,"Furniture"},
 {"sacks_stash_wagon_10","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_wagon_10.cgf",0,"Furniture"},
 {"sacks_stash_wagon_11","objects/manmade/common_furniture/sacks/sack_stash/sacks_stash_wagon_11.cgf",0,"Furniture"},
 {"sack_wearable","objects/manmade/common_furniture/sacks/sack_wearable.cgf",0,"Furniture"},
 {"sack_wearable_dark","objects/manmade/common_furniture/sacks/sack_wearable_dark.cgf",0,"Furniture"},
 {"samuels_pouch_anim","objects/manmade/common_furniture/sacks/samuels_pouch_anim.cgf",0,"Furniture"},
 {"wooden_scoop","objects/manmade/common_furniture/sacks/wooden_scoop.cgf",0,"Furniture"},
 {"wooden_scoop_flour","objects/manmade/common_furniture/sacks/wooden_scoop_flour.cgf",0,"Furniture"},
 {"bookshelf_fancy_a","objects/manmade/common_furniture/shelves/bookshelf_fancy_a.cgf",0,"Furniture"},
 {"bookshelf_fancy_b","objects/manmade/common_furniture/shelves/bookshelf_fancy_b.cgf",0,"Furniture"},
 {"bookshelf_fancy_c","objects/manmade/common_furniture/shelves/bookshelf_fancy_c.cgf",0,"Furniture"},
 {"bookshelf_new","objects/manmade/common_furniture/shelves/bookshelf_new.cgf",0,"Furniture"},
 {"bookshelf_new_closed","objects/manmade/common_furniture/shelves/bookshelf_new_closed.cgf",0,"Furniture"},
 {"bookshelf_rustic_a","objects/manmade/common_furniture/shelves/bookshelf_rustic_a.cgf",0,"Furniture"},
 {"shelf_fancy_a","objects/manmade/common_furniture/shelves/shelf_fancy_a.cgf",0,"Furniture"},
 {"shelf_fancy_b","objects/manmade/common_furniture/shelves/shelf_fancy_b.cgf",0,"Furniture"},
 {"shelf_fancy_d","objects/manmade/common_furniture/shelves/shelf_fancy_d.cgf",0,"Furniture"},
 {"shelf_fancy_e","objects/manmade/common_furniture/shelves/shelf_fancy_e.cgf",0,"Furniture"},
 {"shelf_fancy_f","objects/manmade/common_furniture/shelves/shelf_fancy_f.cgf",0,"Furniture"},
 {"shelf_fancy_g","objects/manmade/common_furniture/shelves/shelf_fancy_g.cgf",0,"Furniture"},
 {"shelf_royal_a","objects/manmade/common_furniture/shelves/shelf_royal_a.cgf",0,"Furniture"},
 {"shelf_royal_b","objects/manmade/common_furniture/shelves/shelf_royal_b.cgf",0,"Furniture"},
 {"shelf_rustic_a","objects/manmade/common_furniture/shelves/shelf_rustic_a.cgf",0,"Furniture"},
 {"shelf_rustic_a2","objects/manmade/common_furniture/shelves/shelf_rustic_a2.cgf",0,"Furniture"},
 {"shelf_rustic_b","objects/manmade/common_furniture/shelves/shelf_rustic_b.cgf",0,"Furniture"},
 {"shelf_rustic_c","objects/manmade/common_furniture/shelves/shelf_rustic_c.cgf",0,"Furniture"},
 {"shelf_rustic_c2","objects/manmade/common_furniture/shelves/shelf_rustic_c2.cgf",0,"Furniture"},
 {"shelf_rustic_c3","objects/manmade/common_furniture/shelves/shelf_rustic_c3.cgf",0,"Furniture"},
 {"shelf_rustic_d","objects/manmade/common_furniture/shelves/shelf_rustic_d.cgf",0,"Furniture"},
 {"shelf_rustic_e","objects/manmade/common_furniture/shelves/shelf_rustic_e.cgf",0,"Furniture"},
 {"shelf_rustic_f","objects/manmade/common_furniture/shelves/shelf_rustic_f.cgf",0,"Furniture"},
 {"shelf_rustic_g","objects/manmade/common_furniture/shelves/shelf_rustic_g.cgf",0,"Furniture"},
 {"shelf_shabby_a","objects/manmade/common_furniture/shelves/shelf_shabby_a.cgf",0,"Furniture"},
 {"shelf_shabby_b","objects/manmade/common_furniture/shelves/shelf_shabby_b.cgf",0,"Furniture"},
 {"shelf_shabby_c","objects/manmade/common_furniture/shelves/shelf_shabby_c.cgf",0,"Furniture"},
 {"shelf_shabby_d","objects/manmade/common_furniture/shelves/shelf_shabby_d.cgf",0,"Furniture"},
 {"shelf_shabby_e","objects/manmade/common_furniture/shelves/shelf_shabby_e.cgf",0,"Furniture"},
 {"shelf_shabby_full_a","objects/manmade/common_furniture/shelves/shelf_shabby_full_a.cgf",0,"Furniture"},
 {"shelf_wall_corner_rustic_a","objects/manmade/common_furniture/shelves/shelf_wall_corner_rustic_a.cgf",0,"Furniture"},
 {"shelf_wall_corner_rustic_b","objects/manmade/common_furniture/shelves/shelf_wall_corner_rustic_b.cgf",0,"Furniture"},
 {"shelf_wall_fancy_c","objects/manmade/common_furniture/shelves/shelf_wall_fancy_c.cgf",0,"Furniture"},
 {"shelf_wall_rustic_a","objects/manmade/common_furniture/shelves/shelf_wall_rustic_a.cgf",0,"Furniture"},
 {"shelf_wall_rustic_b","objects/manmade/common_furniture/shelves/shelf_wall_rustic_b.cgf",0,"Furniture"},
 {"shelf_wall_rustic_d","objects/manmade/common_furniture/shelves/shelf_wall_rustic_d.cgf",0,"Furniture"},
 {"shelf_wall_rustic_f","objects/manmade/common_furniture/shelves/shelf_wall_rustic_f.cgf",0,"Furniture"},
 {"table_fancy_a","objects/manmade/common_furniture/tables/table_fancy_a.cgf",0,"Furniture"},
 {"table_fancy_a_large","objects/manmade/common_furniture/tables/table_fancy_a_large.cgf",0,"Furniture"},
 {"table_fancy_a_long","objects/manmade/common_furniture/tables/table_fancy_a_long.cgf",0,"Furniture"},
 {"table_fancy_a_square_large","objects/manmade/common_furniture/tables/table_fancy_a_square_large.cgf",0,"Furniture"},
 {"table_fancy_a_square_small","objects/manmade/common_furniture/tables/table_fancy_a_square_small.cgf",0,"Furniture"},
 {"table_fancy_b","objects/manmade/common_furniture/tables/table_fancy_b.cgf",0,"Furniture"},
 {"table_fancy_b_round","objects/manmade/common_furniture/tables/table_fancy_b_round.cgf",0,"Furniture"},
 {"table_fancy_c_160_carved","objects/manmade/common_furniture/tables/table_fancy_c_160_carved.cgf",0,"Furniture"},
 {"table_fancy_d_230_dark","objects/manmade/common_furniture/tables/table_fancy_d_230_dark.cgf",0,"Furniture"},
 {"table_rustic_a_narrow","objects/manmade/common_furniture/tables/table_rustic_a_narrow.cgf",0,"Furniture"},
 {"table_rustic_a_small","objects/manmade/common_furniture/tables/table_rustic_a_small.cgf",0,"Furniture"},
 {"table_rustic_b","objects/manmade/common_furniture/tables/table_rustic_b.cgf",0,"Furniture"},
 {"table_rustic_b_160","objects/manmade/common_furniture/tables/table_rustic_b_160.cgf",0,"Furniture"},
 {"table_rustic_b_230","objects/manmade/common_furniture/tables/table_rustic_b_230.cgf",0,"Furniture"},
 {"table_rustic_c_160","objects/manmade/common_furniture/tables/table_rustic_c_160.cgf",0,"Furniture"},
 {"table_rustic_c_230","objects/manmade/common_furniture/tables/table_rustic_c_230.cgf",0,"Furniture"},
 {"table_rustic_c_large","objects/manmade/common_furniture/tables/table_rustic_c_large.cgf",0,"Furniture"},
 {"table_rustic_c_square","objects/manmade/common_furniture/tables/table_rustic_c_square.cgf",0,"Furniture"},
 {"table_rustic_d_160","objects/manmade/common_furniture/tables/table_rustic_d_160.cgf",0,"Furniture"},
 {"table_rustic_d_230","objects/manmade/common_furniture/tables/table_rustic_d_230.cgf",0,"Furniture"},
 {"table_rustic_e","objects/manmade/common_furniture/tables/table_rustic_e.cgf",0,"Furniture"},
 {"table_shabby_a_160_bright","objects/manmade/common_furniture/tables/table_shabby_a_160_bright.cgf",0,"Furniture"},
 {"table_shabby_b_230_bright","objects/manmade/common_furniture/tables/table_shabby_b_230_bright.cgf",0,"Furniture"},
 {"table_shabby_c_300_bright","objects/manmade/common_furniture/tables/table_shabby_c_300_bright.cgf",0,"Furniture"},
 {"table_shabby_d_160_rough","objects/manmade/common_furniture/tables/table_shabby_d_160_rough.cgf",0,"Furniture"},
 {"table_shabby_d_230_rough","objects/manmade/common_furniture/tables/table_shabby_d_230_rough.cgf",0,"Furniture"},
 {"table_shabby_d_80_rough","objects/manmade/common_furniture/tables/table_shabby_d_80_rough.cgf",0,"Furniture"},
 {"table_shabby_e","objects/manmade/common_furniture/tables/table_shabby_e.cgf",0,"Furniture"},
 {"table_small_a","objects/manmade/common_furniture/tables/table_small_a.cgf",0,"Furniture"},
 {"cloth_tub_fancy","objects/manmade/common_furniture/tubs/cloth_tub_fancy.cgf",0,"Furniture"},
 {"cloth_tub_fancy_wide","objects/manmade/common_furniture/tubs/cloth_tub_fancy_wide.cgf",0,"Furniture"},
 {"cloth_tub_filling","objects/manmade/common_furniture/tubs/cloth_tub_filling.cgf",0,"Furniture"},
 {"cloth_tub_shabby","objects/manmade/common_furniture/tubs/cloth_tub_shabby.cgf",0,"Furniture"},
 {"wash_tub_a","objects/manmade/common_furniture/tubs/wash_tub_a.cgf",0,"Furniture"},
 {"water_tub_a","objects/manmade/common_furniture/tubs/water_tub_a.cgf",0,"Furniture"},
 {"water_tub_a_half_full","objects/manmade/common_furniture/tubs/water_tub_a_half_full.cgf",0,"Furniture"},
 {"water_tub_b","objects/manmade/common_furniture/tubs/water_tub_b.cgf",0,"Furniture"},
 {"water_tub_blood","objects/manmade/common_furniture/tubs/water_tub_blood.cgf",0,"Furniture"},
 {"water_tub_c","objects/manmade/common_furniture/tubs/water_tub_c.cgf",0,"Furniture"},
 {"water_tub_d","objects/manmade/common_furniture/tubs/water_tub_d.cgf",0,"Furniture"},
 {"water_tub_poo","objects/manmade/common_furniture/tubs/water_tub_poo.cgf",0,"Furniture"},
 {"water_tub_shabby","objects/manmade/common_furniture/tubs/water_tub_shabby.cgf",0,"Furniture"},
 {"water_tub_shabby_full","objects/manmade/common_furniture/tubs/water_tub_shabby_full.cgf",0,"Furniture"},
 {"water_tub_wide","objects/manmade/common_furniture/tubs/water_tub_wide.cgf",0,"Furniture"},
 {"water_tub_wide_half_full","objects/manmade/common_furniture/tubs/water_tub_wide_half_full.cgf",0,"Furniture"},
 {"barn_door_a_left","objects/manmade/common_fixtures/doors/barn_door_a_left.cgf",0,"Interior"},
 {"barn_door_a_left_hinges","objects/manmade/common_fixtures/doors/barn_door_a_left_hinges.cgf",0,"Interior"},
 {"barn_door_a_right","objects/manmade/common_fixtures/doors/barn_door_a_right.cgf",0,"Interior"},
 {"barn_door_a_right_hinges","objects/manmade/common_fixtures/doors/barn_door_a_right_hinges.cgf",0,"Interior"},
 {"door_grille_static_left","objects/manmade/common_fixtures/doors/door_grille_static_left.cgf",0,"Interior"},
 {"door_grille_static_right","objects/manmade/common_fixtures/doors/door_grille_static_right.cgf",0,"Interior"},
 {"gate_a_doors","objects/manmade/common_fixtures/doors/gate_a_doors.cgf",0,"Interior"},
 {"gate_a_doors_opened","objects/manmade/common_fixtures/doors/gate_a_doors_opened.cgf",0,"Interior"},
 {"gate_a_doors_right","objects/manmade/common_fixtures/doors/gate_a_doors_right.cgf",0,"Interior"},
 {"gate_b_doors","objects/manmade/common_fixtures/doors/gate_b_doors.cgf",0,"Interior"},
 {"gate_b_doors_v2","objects/manmade/common_fixtures/doors/gate_b_doors_v2.cgf",0,"Interior"},
 {"gate_b_doors_wing_left","objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",0,"Interior"},
 {"gate_b_doors_wing_left_cs","objects/manmade/common_fixtures/doors/gate_b_doors_wing_left_cs.cgf",0,"Interior"},
 {"gate_b_doors_wing_right","objects/manmade/common_fixtures/doors/gate_b_doors_wing_right.cgf",0,"Interior"},
 {"gate_b_doors_wing_right_cs","objects/manmade/common_fixtures/doors/gate_b_doors_wing_right_cs.cgf",0,"Interior"},
 {"gate_blocks_b_door","objects/manmade/common_fixtures/doors/gate_blocks_b_door.cgf",0,"Interior"},
 {"gate_blocks_b_door_left","objects/manmade/common_fixtures/doors/gate_blocks_b_door_left.cgf",0,"Interior"},
 {"gate_blocks_b_door_left_cs","objects/manmade/common_fixtures/doors/gate_blocks_b_door_left_cs.cgf",0,"Interior"},
 {"gate_blocks_b_door_open","objects/manmade/common_fixtures/doors/gate_blocks_b_door_open.cgf",0,"Interior"},
 {"gate_blocks_b_door_right","objects/manmade/common_fixtures/doors/gate_blocks_b_door_right.cgf",0,"Interior"},
 {"gate_blocks_b_door_right_cs","objects/manmade/common_fixtures/doors/gate_blocks_b_door_right_cs.cgf",0,"Interior"},
 {"gate_c_doors_opened","objects/manmade/common_fixtures/doors/gate_c_doors_opened.cgf",0,"Interior"},
 {"gate_cellar_close","objects/manmade/common_fixtures/doors/gate_cellar_close.cgf",0,"Interior"},
 {"gate_cellar_open","objects/manmade/common_fixtures/doors/gate_cellar_open.cgf",0,"Interior"},
 {"gate_d_doors_closed","objects/manmade/common_fixtures/doors/gate_d_doors_closed.cgf",0,"Interior"},
 {"gate_d_doors_opened","objects/manmade/common_fixtures/doors/gate_d_doors_opened.cgf",0,"Interior"},
 {"gate_d_doors_opened_b","objects/manmade/common_fixtures/doors/gate_d_doors_opened_b.cgf",0,"Interior"},
 {"gate_e_doors_opened","objects/manmade/common_fixtures/doors/gate_e_doors_opened.cgf",0,"Interior"},
 {"gate_f_doors_opened","objects/manmade/common_fixtures/doors/gate_f_doors_opened.cgf",0,"Interior"},
 {"gate_grille_static","objects/manmade/common_fixtures/doors/gate_grille_static.cgf",0,"Interior"},
 {"gate_metal_static","objects/manmade/common_fixtures/doors/gate_metal_static.cgf",0,"Interior"},
 {"lvl1_door_a_static","objects/manmade/common_fixtures/doors/lvl1_door_a_static.cgf",0,"Interior"},
 {"lvl2_door_a_static","objects/manmade/common_fixtures/doors/lvl2_door_a_static.cgf",0,"Interior"},
 {"lvl4_door_b_static","objects/manmade/common_fixtures/doors/lvl4_door_b_static.cgf",0,"Interior"},
 {"chimney_a","objects/manmade/common_fixtures/fireplaces/chimney_a.cgf",0,"Interior"},
 {"fireplace_1s_6r_b","objects/manmade/common_fixtures/fireplaces/fireplace_1s_6r_b.cgf",0,"Interior"},
 {"fireplace_a","objects/manmade/common_fixtures/fireplaces/fireplace_a.cgf",0,"Interior"},
 {"fireplace_a_chimney","objects/manmade/common_fixtures/fireplaces/fireplace_a_chimney.cgf",0,"Interior"},
 {"fireplace_aulitz","objects/manmade/common_fixtures/fireplaces/fireplace_aulitz.cgf",0,"Interior"},
 {"fireplace_b","objects/manmade/common_fixtures/fireplaces/fireplace_b.cgf",0,"Interior"},
 {"fireplace_c","objects/manmade/common_fixtures/fireplaces/fireplace_c.cgf",0,"Interior"},
 {"fireplace_d","objects/manmade/common_fixtures/fireplaces/fireplace_d.cgf",0,"Interior"},
 {"fireplace_e","objects/manmade/common_fixtures/fireplaces/fireplace_e.cgf",0,"Interior"},
 {"fireplace_plaster_corner","objects/manmade/common_fixtures/fireplaces/fireplace_plaster_corner.cgf",0,"Interior"},
 {"grid_fireplace","objects/manmade/common_fixtures/fireplaces/grid_fireplace.cgf",0,"Interior"},
 {"grid_fireplace_b","objects/manmade/common_fixtures/fireplaces/grid_fireplace_b.cgf",0,"Interior"},
 {"hot_plate_fireplace","objects/manmade/common_fixtures/fireplaces/hot_plate_fireplace.cgf",0,"Interior"},
 {"stone_stove","objects/manmade/common_fixtures/fireplaces/stone_stove.cgf",0,"Interior"},
 {"stove_ceramic_a","objects/manmade/common_fixtures/fireplaces/stove_ceramic_a.cgf",0,"Interior"},
 {"stove_door","objects/manmade/common_fixtures/fireplaces/stove_door.cgf",0,"Interior"},
 {"stove_fireplace","objects/manmade/common_fixtures/fireplaces/stove_fireplace.cgf",0,"Interior"},
 {"stove_fireplace_base","objects/manmade/common_fixtures/fireplaces/stove_fireplace_base.cgf",0,"Interior"},
 {"stove_fireplace_extend","objects/manmade/common_fixtures/fireplaces/stove_fireplace_extend.cgf",0,"Interior"},
 {"stove_fireplace_v2","objects/manmade/common_fixtures/fireplaces/stove_fireplace_v2.cgf",0,"Interior"},
 {"stove_fireplace_v2_nowall","objects/manmade/common_fixtures/fireplaces/stove_fireplace_v2_nowall.cgf",0,"Interior"},
 {"stove_fireplace_v3","objects/manmade/common_fixtures/fireplaces/stove_fireplace_v3.cgf",0,"Interior"},
 {"stove_fireplace_v4","objects/manmade/common_fixtures/fireplaces/stove_fireplace_v4.cgf",0,"Interior"},
 {"stove_round_a","objects/manmade/common_fixtures/fireplaces/stove_round_a.cgf",0,"Interior"},
 {"stove_tiled_b","objects/manmade/common_fixtures/fireplaces/stove_tiled_b.cgf",0,"Interior"},
 {"stove_tiled_c","objects/manmade/common_fixtures/fireplaces/stove_tiled_c.cgf",0,"Interior"},
 {"stove_timber","objects/manmade/common_fixtures/fireplaces/stove_timber.cgf",0,"Interior"},
 {"ladder","objects/manmade/common_fixtures/ladders/ladder.cgf",0,"Interior"},
 {"ladder_rustic_225","objects/manmade/common_fixtures/ladders/ladder_rustic_225.cgf",0,"Interior"},
 {"ladder_rustic_250","objects/manmade/common_fixtures/ladders/ladder_rustic_250.cgf",0,"Interior"},
 {"ladder_rustic_300","objects/manmade/common_fixtures/ladders/ladder_rustic_300.cgf",0,"Interior"},
 {"ladder_rustic_350","objects/manmade/common_fixtures/ladders/ladder_rustic_350.cgf",0,"Interior"},
 {"ladder_rustic_400","objects/manmade/common_fixtures/ladders/ladder_rustic_400.cgf",0,"Interior"},
 {"ladder_rustic_475","objects/manmade/common_fixtures/ladders/ladder_rustic_475.cgf",0,"Interior"},
 {"ladder_rustic_575","objects/manmade/common_fixtures/ladders/ladder_rustic_575.cgf",0,"Interior"},
 {"ladder_siege_10m","objects/manmade/common_fixtures/ladders/ladder_siege_10m.cgf",0,"Interior"},
 {"ladder_siege_10m_long","objects/manmade/common_fixtures/ladders/ladder_siege_10m_long.cgf",0,"Interior"},
 {"doorstep_stone_a","objects/manmade/common_fixtures/stairs/doorstep_stone_a.cgf",0,"Interior"},
 {"stairs_125_narrow","objects/manmade/common_fixtures/stairs/stairs_125_narrow.cgf",0,"Interior"},
 {"stairs_170_wide","objects/manmade/common_fixtures/stairs/stairs_170_wide.cgf",0,"Interior"},
 {"stairs_220_wooden_handrail_a","objects/manmade/common_fixtures/stairs/stairs_220_wooden_handrail_a.cgf",0,"Interior"},
 {"stairs_350_wide_wooden","objects/manmade/common_fixtures/stairs/stairs_350_wide_wooden.cgf",0,"Interior"},
 {"stairs_350_wide_wooden_railing","objects/manmade/common_fixtures/stairs/stairs_350_wide_wooden_railing.cgf",0,"Interior"},
 {"stairs_350_wooden","objects/manmade/common_fixtures/stairs/stairs_350_wooden.cgf",0,"Interior"},
 {"stairs_360_stone_a","objects/manmade/common_fixtures/stairs/stairs_360_stone_a.cgf",0,"Interior"},
 {"stairs_plank_rough_long_a","objects/manmade/common_fixtures/stairs/stairs_plank_rough_long_a.cgf",0,"Interior"},
 {"stairs_plank_rough_single_a","objects/manmade/common_fixtures/stairs/stairs_plank_rough_single_a.cgf",0,"Interior"},
 {"stairs_plank_rough_single_b","objects/manmade/common_fixtures/stairs/stairs_plank_rough_single_b.cgf",0,"Interior"},
 {"stairs_platform_a","objects/manmade/common_fixtures/stairs/stairs_platform_a.cgf",0,"Interior"},
 {"barn_a_base","objects/manmade/structures/industrial/barns/barn_a_base.cgf",0,"Farm"},
 {"barn_ab_base","objects/manmade/structures/industrial/barns/barn_ab_base.cgf",0,"Farm"},
 {"barn_ab_roof","objects/manmade/structures/industrial/barns/barn_ab_roof.cgf",0,"Farm"},
 {"barn_big_a","objects/manmade/structures/industrial/barns/barn_big_a.cgf",0,"Farm"},
 {"barn_big_a_bull","objects/manmade/structures/industrial/barns/barn_big_a_bull.cgf",0,"Farm"},
 {"barn_h_base","objects/manmade/structures/industrial/barns/barn_h_base.cgf",0,"Farm"},
 {"barn_h_roof","objects/manmade/structures/industrial/barns/barn_h_roof.cgf",0,"Farm"},
 {"barn_i","objects/manmade/structures/industrial/barns/barn_i.cgf",0,"Farm"},
 {"barn_j","objects/manmade/structures/industrial/barns/barn_j.cgf",0,"Farm"},
 {"barn_l","objects/manmade/structures/industrial/barns/barn_l.cgf",0,"Farm"},
 {"barn_logwall_thatchroof_a","objects/manmade/structures/industrial/barns/barn_logwall_thatchroof_a.cgf",0,"Farm"},
 {"barn_n","objects/manmade/structures/industrial/barns/barn_n.cgf",0,"Farm"},
 {"barn_n_thatch","objects/manmade/structures/industrial/barns/barn_n_thatch.cgf",0,"Farm"},
 {"barn_old","objects/manmade/structures/industrial/barns/barn_old.cgf",0,"Farm"},
 {"barn_old_b","objects/manmade/structures/industrial/barns/barn_old_b.cgf",0,"Farm"},
 {"barn_old_roof","objects/manmade/structures/industrial/barns/barn_old_roof.cgf",0,"Farm"},
 {"barn_q","objects/manmade/structures/industrial/barns/barn_q.cgf",0,"Farm"},
 {"barn_r","objects/manmade/structures/industrial/barns/barn_r.cgf",0,"Farm"},
 {"barn_s","objects/manmade/structures/industrial/barns/barn_s.cgf",0,"Farm"},
 {"barn_t","objects/manmade/structures/industrial/barns/barn_t.cgf",0,"Farm"},
 {"barn_t_short","objects/manmade/structures/industrial/barns/barn_t_short.cgf",0,"Farm"},
 {"barn_u","objects/manmade/structures/industrial/barns/barn_u.cgf",0,"Farm"},
 {"barn_u_planks","objects/manmade/structures/industrial/barns/barn_u_planks.cgf",0,"Farm"},
 {"barn_walkthrough_a","objects/manmade/structures/industrial/barns/barn_walkthrough_a.cgf",0,"Farm"},
 {"barn_walkthrough_b","objects/manmade/structures/industrial/barns/barn_walkthrough_b.cgf",0,"Farm"},
 {"barn_semin","objects/manmade/structures/industrial/barns/unique/semin/barn_semin.cgf",0,"Farm"},
 {"trader_barn_part","objects/manmade/structures/industrial/barns/unique/troskovice/trader_barn_part.cgf",0,"Farm"},
 {"troskovice_3_barn_2","objects/manmade/structures/industrial/barns/unique/troskovice/troskovice_3_barn_2.cgf",0,"Farm"},
 {"troskovice_3_barn_2_roof","objects/manmade/structures/industrial/barns/unique/troskovice/troskovice_3_barn_2_roof.cgf",0,"Farm"},
 {"coop_a","objects/manmade/structures/industrial/coops/coop_a.cgf",0,"Farm"},
 {"coop_b","objects/manmade/structures/industrial/coops/coop_b.cgf",0,"Farm"},
 {"coop_b_trunk","objects/manmade/structures/industrial/coops/coop_b_trunk.cgf",0,"Farm"},
 {"coop_c","objects/manmade/structures/industrial/coops/coop_c.cgf",0,"Farm"},
 {"coop_d","objects/manmade/structures/industrial/coops/coop_d.cgf",0,"Farm"},
 {"kennel_a","objects/manmade/structures/industrial/dog_kennels/kennel_a.cgf",0,"Farm"},
 {"kennel_b","objects/manmade/structures/industrial/dog_kennels/kennel_b.cgf",0,"Farm"},
 {"huntsman_kennel_a","objects/manmade/structures/industrial/dog_kennels/unique/vidlak/huntsman_kennel_a.cgf",0,"Farm"},
 {"drying_house_a","objects/manmade/structures/industrial/drying_house/drying_house_a.cgf",0,"Farm"},
 {"drying_rack_a","objects/manmade/structures/industrial/drying_house/drying_rack_a.cgf",0,"Farm"},
 {"granary_a","objects/manmade/structures/industrial/granaries/granary_a.cgf",0,"Farm"},
 {"granary_a_basewall","objects/manmade/structures/industrial/granaries/granary_a_basewall.cgf",0,"Farm"},
 {"granary_c","objects/manmade/structures/industrial/granaries/granary_c.cgf",0,"Farm"},
 {"granary_d","objects/manmade/structures/industrial/granaries/granary_d.cgf",0,"Farm"},
 {"granary_e","objects/manmade/structures/industrial/granaries/granary_e.cgf",0,"Farm"},
 {"granary_f","objects/manmade/structures/industrial/granaries/granary_f.cgf",0,"Farm"},
 {"hay_barrack_a","objects/manmade/structures/industrial/hay/hay_barrack_a.cgf",0,"Farm"},
 {"hay_barrack_b","objects/manmade/structures/industrial/hay/hay_barrack_b.cgf",0,"Farm"},
 {"hay_barrack_roof_a","objects/manmade/structures/industrial/hay/hay_barrack_roof_a.cgf",0,"Farm"},
 {"hay_barrack_roof_b","objects/manmade/structures/industrial/hay/hay_barrack_roof_b.cgf",0,"Farm"},
 {"hay_feeder_a","objects/manmade/structures/industrial/hay/hay_feeder_a.cgf",0,"Farm"},
 {"hay_pile_a","objects/manmade/structures/industrial/hay/hay_pile_a.cgf",0,"Farm"},
 {"hay_pile_b","objects/manmade/structures/industrial/hay/hay_pile_b.cgf",0,"Farm"},
 {"hay_pile_b_half","objects/manmade/structures/industrial/hay/hay_pile_b_half.cgf",0,"Farm"},
 {"hay_sheaf_a","objects/manmade/structures/industrial/hay/hay_sheaf_a.cgf",0,"Farm"},
 {"hay_sheaf_b","objects/manmade/structures/industrial/hay/hay_sheaf_b.cgf",0,"Farm"},
 {"hay_small_pile_a","objects/manmade/structures/industrial/hay/hay_small_pile_a.cgf",0,"Farm"},
 {"hay_small_pile_b","objects/manmade/structures/industrial/hay/hay_small_pile_b.cgf",0,"Farm"},
 {"hay_small_pile_c","objects/manmade/structures/industrial/hay/hay_small_pile_c.cgf",0,"Farm"},
 {"hay_stand_aa","objects/manmade/structures/industrial/hay/hay_stand_aa.cgf",0,"Farm"},
 {"hay_stand_ab","objects/manmade/structures/industrial/hay/hay_stand_ab.cgf",0,"Farm"},
 {"hay_stand_ac","objects/manmade/structures/industrial/hay/hay_stand_ac.cgf",0,"Farm"},
 {"hay_stand_ad","objects/manmade/structures/industrial/hay/hay_stand_ad.cgf",0,"Farm"},
 {"hay_stand_ba","objects/manmade/structures/industrial/hay/hay_stand_ba.cgf",0,"Farm"},
 {"hay_stand_bb","objects/manmade/structures/industrial/hay/hay_stand_bb.cgf",0,"Farm"},
 {"hay_stand_bb_green","objects/manmade/structures/industrial/hay/hay_stand_bb_green.cgf",0,"Farm"},
 {"hay_stand_bc","objects/manmade/structures/industrial/hay/hay_stand_bc.cgf",0,"Farm"},
 {"hay_stand_ca","objects/manmade/structures/industrial/hay/hay_stand_ca.cgf",0,"Farm"},
 {"hay_stand_cb","objects/manmade/structures/industrial/hay/hay_stand_cb.cgf",0,"Farm"},
 {"hay_stand_cc","objects/manmade/structures/industrial/hay/hay_stand_cc.cgf",0,"Farm"},
 {"pigstie_a","objects/manmade/structures/industrial/pigsties/pigstie_a.cgf",0,"Farm"},
 {"round_thatched_pigsty","objects/manmade/structures/industrial/pigsties/round_thatched_pigsty.cgf",0,"Farm"},
 {"low_thatched_shed_a","objects/manmade/structures/industrial/sheds/low_thatched_shed_a.cgf",0,"Farm"},
 {"shed_a","objects/manmade/structures/industrial/sheds/shed_a.cgf",0,"Farm"},
 {"shed_b","objects/manmade/structures/industrial/sheds/shed_b.cgf",0,"Farm"},
 {"shed_c","objects/manmade/structures/industrial/sheds/shed_c.cgf",0,"Farm"},
 {"shed_d","objects/manmade/structures/industrial/sheds/shed_d.cgf",0,"Farm"},
 {"shed_e","objects/manmade/structures/industrial/sheds/shed_e.cgf",0,"Farm"},
 {"shed_f","objects/manmade/structures/industrial/sheds/shed_f.cgf",0,"Farm"},
 {"shed_g","objects/manmade/structures/industrial/sheds/shed_g.cgf",0,"Farm"},
 {"shed_h","objects/manmade/structures/industrial/sheds/shed_h.cgf",0,"Farm"},
 {"shed_i","objects/manmade/structures/industrial/sheds/shed_i.cgf",0,"Farm"},
 {"shed_kh_a","objects/manmade/structures/industrial/sheds/shed_kh_a.cgf",0,"Farm"},
 {"shed_kh_a_gable","objects/manmade/structures/industrial/sheds/shed_kh_a_gable.cgf",0,"Farm"},
 {"shed_kh_a_gable_climb_through","objects/manmade/structures/industrial/sheds/shed_kh_a_gable_climb_through.cgf",0,"Farm"},
 {"shed_kh_b","objects/manmade/structures/industrial/sheds/shed_kh_b.cgf",0,"Farm"},
 {"shed_kh_b_gable","objects/manmade/structures/industrial/sheds/shed_kh_b_gable.cgf",0,"Farm"},
 {"shed_kh_b_support","objects/manmade/structures/industrial/sheds/shed_kh_b_support.cgf",0,"Farm"},
 {"shed_kh_c","objects/manmade/structures/industrial/sheds/shed_kh_c.cgf",0,"Farm"},
 {"shed_kh_c_gable","objects/manmade/structures/industrial/sheds/shed_kh_c_gable.cgf",0,"Farm"},
 {"shed_kh_d","objects/manmade/structures/industrial/sheds/shed_kh_d.cgf",0,"Farm"},
 {"shed_kh_d_gable_planks","objects/manmade/structures/industrial/sheds/shed_kh_d_gable_planks.cgf",0,"Farm"},
 {"shed_kh_e","objects/manmade/structures/industrial/sheds/shed_kh_e.cgf",0,"Farm"},
 {"shed_kh_e_b","objects/manmade/structures/industrial/sheds/shed_kh_e_b.cgf",0,"Farm"},
 {"shed_kh_e_b_floor","objects/manmade/structures/industrial/sheds/shed_kh_e_b_floor.cgf",0,"Farm"},
 {"shed_kh_f","objects/manmade/structures/industrial/sheds/shed_kh_f.cgf",0,"Farm"},
 {"shed_kh_g","objects/manmade/structures/industrial/sheds/shed_kh_g.cgf",0,"Farm"},
 {"shed_small_a","objects/manmade/structures/industrial/sheds/shed_small_a.cgf",0,"Farm"},
 {"shed_small_b","objects/manmade/structures/industrial/sheds/shed_small_b.cgf",0,"Farm"},
 {"shed_small_c","objects/manmade/structures/industrial/sheds/shed_small_c.cgf",0,"Farm"},
 {"thatched_opened_shed_a","objects/manmade/structures/industrial/sheds/thatched_opened_shed_a.cgf",0,"Farm"},
 {"thatched_opened_shed_b","objects/manmade/structures/industrial/sheds/thatched_opened_shed_b.cgf",0,"Farm"},
 {"thatched_opened_shed_c","objects/manmade/structures/industrial/sheds/thatched_opened_shed_c.cgf",0,"Farm"},
 {"shed_vineyard","objects/manmade/structures/industrial/sheds/unique/lorec/shed_vineyard.cgf",0,"Farm"},
 {"shed_vineyard_walls","objects/manmade/structures/industrial/sheds/unique/lorec/shed_vineyard_walls.cgf",0,"Farm"},
 {"tavern_shed_a","objects/manmade/structures/industrial/sheds/unique/troskovice/tavern_shed_a.cgf",0,"Farm"},
 {"troskovice_tavern_shed","objects/manmade/structures/industrial/sheds/unique/troskovice/troskovice_tavern_shed.cgf",0,"Farm"},
 {"herbalist_hut_coop_a","objects/manmade/structures/industrial/sheds/unique/vezicko/herbalist_hut_coop_a.cgf",0,"Farm"},
 {"herbalist_hut_shelter_a","objects/manmade/structures/industrial/sheds/unique/vezicko/herbalist_hut_shelter_a.cgf",0,"Farm"},
 {"woodshed","objects/manmade/structures/industrial/sheds/woodshed.cgf",0,"Farm"},
 {"coal_forge","objects/manmade/structures/industrial/smitheries/coal_forge.cgf",0,"Farm"},
 {"coal_forge_small_a","objects/manmade/structures/industrial/smitheries/coal_forge_small_a.cgf",0,"Farm"},
 {"forge_big_a","objects/manmade/structures/industrial/smitheries/forge_big_a.cgf",0,"Farm"},
 {"chmelna_02_blacksmith","objects/manmade/structures/industrial/smitheries/unique/chmelna/chmelna_02_blacksmith.cgf",0,"Farm"},
 {"corner_timbered_a","objects/manmade/structures/industrial/smitheries/unique/dlc2/corner_timbered_a.cgf",0,"Farm"},
 {"dlc2_baldachin_base","objects/manmade/structures/industrial/smitheries/unique/dlc2/dlc2_baldachin_base.cgf",0,"Farm"},
 {"dlc2_baldachin_roof","objects/manmade/structures/industrial/smitheries/unique/dlc2/dlc2_baldachin_roof.cgf",0,"Farm"},
 {"floor_tiles_pile_a","objects/manmade/structures/industrial/smitheries/unique/dlc2/floor_tiles_pile_a.cgf",0,"Farm"},
 {"floor_tiles_pile_b","objects/manmade/structures/industrial/smitheries/unique/dlc2/floor_tiles_pile_b.cgf",0,"Farm"},
 {"floor_tiles_pile_c","objects/manmade/structures/industrial/smitheries/unique/dlc2/floor_tiles_pile_c.cgf",0,"Farm"},
 {"smithery_dlc2_d_mirrored","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_d_mirrored.cgf",0,"Farm"},
 {"smithery_dlc2_d_mirrored_for_navmesh","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_d_mirrored_for_navmesh.cgf",0,"Farm"},
 {"smithery_dlc2_d_mirrored_roof","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_d_mirrored_roof.cgf",0,"Farm"},
 {"smithery_dlc2_ext_firstfloor","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_ext_firstfloor.cgf",0,"Farm"},
 {"smithery_dlc2_ext_firstfloor_back","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_ext_firstfloor_back.cgf",0,"Farm"},
 {"smithery_dlc2_ext_gable_back","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_ext_gable_back.cgf",0,"Farm"},
 {"smithery_dlc2_fixed","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_fixed.cgf",0,"Farm"},
 {"smithery_dlc2_fixed_ext_firstfloor","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_fixed_ext_firstfloor.cgf",0,"Farm"},
 {"smithery_dlc2_fixed_ext_firstfloor_back","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_fixed_ext_firstfloor_back.cgf",0,"Farm"},
 {"smithery_dlc2_fixed_ext_gable_back","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_fixed_ext_gable_back.cgf",0,"Farm"},
 {"smithery_dlc2_fixed_ext_gable_dovetail","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_fixed_ext_gable_dovetail.cgf",0,"Farm"},
 {"smithery_dlc2_fixed_ext_gable_planks","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_fixed_ext_gable_planks.cgf",0,"Farm"},
 {"smithery_dlc2_fixed_ext_gable_plaster","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_fixed_ext_gable_plaster.cgf",0,"Farm"},
 {"smithery_dlc2_fixed_ext_groundfloor","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_fixed_ext_groundfloor.cgf",0,"Farm"},
 {"smithery_dlc2_fixed_ext_groundfloor_back","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_fixed_ext_groundfloor_back.cgf",0,"Farm"},
 {"smithery_dlc2_fixed_ext_roof_shingle","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_fixed_ext_roof_shingle.cgf",0,"Farm"},
 {"smithery_dlc2_fixed_ext_roof_thatch","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_fixed_ext_roof_thatch.cgf",0,"Farm"},
 {"smithery_dlc2_fixed_int_cellar","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_fixed_int_cellar.cgf",0,"Farm"},
 {"smithery_dlc2_fixed_int_firstfloor","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_fixed_int_firstfloor.cgf",0,"Farm"},
 {"smithery_dlc2_fixed_int_firstfloor_plaster","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_fixed_int_firstfloor_plaster.cgf",0,"Farm"},
 {"smithery_dlc2_fixed_int_forge","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_fixed_int_forge.cgf",0,"Farm"},
 {"smithery_dlc2_fixed_int_kitchen","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_fixed_int_kitchen.cgf",0,"Farm"},
 {"smithery_dlc2_fixed_int_stove","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_fixed_int_stove.cgf",0,"Farm"},
 {"smithery_dlc2_int_cellar","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_int_cellar.cgf",0,"Farm"},
 {"smithery_dlc2_int_forge_object","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_int_forge_object.cgf",0,"Farm"},
 {"smithery_dlc2_wallpaint_d","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_wallpaint_d.cgf",0,"Farm"},
 {"smithery_dlc2_wallpaint_d_2","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_wallpaint_d_2.cgf",0,"Farm"},
 {"smithery_dlc2_wallpaint_d_5","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_wallpaint_d_5.cgf",0,"Farm"},
 {"smithery_dlc2_wallpaint_e","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_wallpaint_e.cgf",0,"Farm"},
 {"smithery_dlc2_wallpainting_int","objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_wallpainting_int.cgf",0,"Farm"},
 {"workshop_chimney_a","objects/manmade/structures/industrial/smitheries/unique/dlc2/workshop_chimney_a.cgf",0,"Farm"},
 {"workshop_chimney_a_mirror","objects/manmade/structures/industrial/smitheries/unique/dlc2/workshop_chimney_a_mirror.cgf",0,"Farm"},
 {"gunsmith","objects/manmade/structures/industrial/smitheries/unique/kutna_hora/gunsmith.cgf",0,"Farm"},
 {"gunsmith_b","objects/manmade/structures/industrial/smitheries/unique/kutna_hora/gunsmith_b.cgf",0,"Farm"},
 {"gunsmith_chimney","objects/manmade/structures/industrial/smitheries/unique/kutna_hora/gunsmith_chimney.cgf",0,"Farm"},
 {"smithery","objects/manmade/structures/industrial/smitheries/unique/nebakov/smithery.cgf",0,"Farm"},
 {"tachov_1_smithy","objects/manmade/structures/industrial/smitheries/unique/tachov/tachov_1_smithy.cgf",0,"Farm"},
 {"stable_a","objects/manmade/structures/industrial/stables/stable_a.cgf",0,"Farm"},
 {"stable_b_attic","objects/manmade/structures/industrial/stables/stable_b_attic.cgf",0,"Farm"},
 {"stable_b_base","objects/manmade/structures/industrial/stables/stable_b_base.cgf",0,"Farm"},
 {"stable_b_base_roof","objects/manmade/structures/industrial/stables/stable_b_base_roof.cgf",0,"Farm"},
 {"stable_b_roof","objects/manmade/structures/industrial/stables/stable_b_roof.cgf",0,"Farm"},
 {"stable_b_shed","objects/manmade/structures/industrial/stables/stable_b_shed.cgf",0,"Farm"},
 {"stable_e","objects/manmade/structures/industrial/stables/stable_e.cgf",0,"Farm"},
 {"stable_f","objects/manmade/structures/industrial/stables/stable_f.cgf",0,"Farm"},
 {"stable_g","objects/manmade/structures/industrial/stables/stable_g.cgf",0,"Farm"},
 {"stable_h","objects/manmade/structures/industrial/stables/stable_h.cgf",0,"Farm"},
 {"stable_i","objects/manmade/structures/industrial/stables/stable_i.cgf",0,"Farm"},
 {"stable_i_shed","objects/manmade/structures/industrial/stables/stable_i_shed.cgf",0,"Farm"},
 {"malesov_studfarm_barn","objects/manmade/structures/industrial/stables/unique/malesov/malesov_studfarm_barn.cgf",0,"Farm"},
 {"stables_nebakov_p1","objects/manmade/structures/industrial/stables/unique/nebakov/stables_nebakov_p1.cgf",0,"Farm"},
 {"stables_nebakov_p1_roof","objects/manmade/structures/industrial/stables/unique/nebakov/stables_nebakov_p1_roof.cgf",0,"Farm"},
 {"stara_kutna_stables","objects/manmade/structures/industrial/stables/unique/stara_kutna/stara_kutna_stables.cgf",0,"Farm"},
 {"trosky_4_stables","objects/manmade/structures/industrial/stables/unique/trosky/trosky_4_stables.cgf",0,"Farm"},
 {"stable_zelejov_b","objects/manmade/structures/industrial/stables/unique/zelejov/stable_zelejov_b.cgf",0,"Farm"},
 {"stable_zelejov_b_thatch_connector","objects/manmade/structures/industrial/stables/unique/zelejov/stable_zelejov_b_thatch_connector.cgf",0,"Farm"},
 {"stable_zelejov_c","objects/manmade/structures/industrial/stables/unique/zelejov/stable_zelejov_c.cgf",0,"Farm"},
 {"trosky_1_building","objects/manmade/structures/industrial/stables/unique/zelejov/trosky_1_building.cgf",0,"Farm"},
 {"latrine_camp_a","objects/manmade/structures/living/outhouses/latrine_camp_a.cgf",0,"Farm"},
 {"latrine_camp_b","objects/manmade/structures/living/outhouses/latrine_camp_b.cgf",0,"Farm"},
 {"latrine_camp_b_abandoned","objects/manmade/structures/living/outhouses/latrine_camp_b_abandoned.cgf",0,"Farm"},
 {"wc_doors","objects/manmade/structures/living/outhouses/wc_doors.cgf",0,"Farm"},
 {"curb_planks_a","objects/manmade/common_decorations/ground_deco/curbs/curb_planks_a.cgf",0,"Yard"},
 {"curb_planks_b","objects/manmade/common_decorations/ground_deco/curbs/curb_planks_b.cgf",0,"Yard"},
 {"curb_planks_segment_long_a","objects/manmade/common_decorations/ground_deco/curbs/curb_planks_segment_long_a.cgf",0,"Yard"},
 {"curb_planks_segment_short_a","objects/manmade/common_decorations/ground_deco/curbs/curb_planks_segment_short_a.cgf",0,"Yard"},
 {"footprints_a","objects/manmade/common_decorations/ground_deco/footprints/footprints_a.cgf",0,"Yard"},
 {"cobblestones_round_a","objects/manmade/common_decorations/ground_deco/stones/cobblestones_round_a.cgf",0,"Yard"},
 {"stones_floor_a","objects/manmade/common_decorations/ground_deco/stones/stones_floor_a.cgf",0,"Yard"},
 {"stones_floor_b","objects/manmade/common_decorations/ground_deco/stones/stones_floor_b.cgf",0,"Yard"},
 {"stones_floor_c","objects/manmade/common_decorations/ground_deco/stones/stones_floor_c.cgf",0,"Yard"},
 {"stones_floor_d","objects/manmade/common_decorations/ground_deco/stones/stones_floor_d.cgf",0,"Yard"},
 {"stones_floor_e","objects/manmade/common_decorations/ground_deco/stones/stones_floor_e.cgf",0,"Yard"},
 {"stones_floor_f","objects/manmade/common_decorations/ground_deco/stones/stones_floor_f.cgf",0,"Yard"},
 {"stones_floor_g","objects/manmade/common_decorations/ground_deco/stones/stones_floor_g.cgf",0,"Yard"},
 {"wall_ruin_stones_a","objects/manmade/common_decorations/ground_deco/stones/wall_ruin_stones_a.cgf",0,"Yard"},
 {"wall_ruin_stones_b","objects/manmade/common_decorations/ground_deco/stones/wall_ruin_stones_b.cgf",0,"Yard"},
 {"wall_ruin_stones_c","objects/manmade/common_decorations/ground_deco/stones/wall_ruin_stones_c.cgf",0,"Yard"},
 {"wall_ruin_stones_d","objects/manmade/common_decorations/ground_deco/stones/wall_ruin_stones_d.cgf",0,"Yard"},
 {"wooden_drain_a","objects/manmade/common_decorations/ground_deco/wooden_drain/wooden_drain_a.cgf",0,"Yard"},
 {"wooden_drain_b","objects/manmade/common_decorations/ground_deco/wooden_drain/wooden_drain_b.cgf",0,"Yard"},
 {"wooden_drain_c","objects/manmade/common_decorations/ground_deco/wooden_drain/wooden_drain_c.cgf",0,"Yard"},
 {"wooden_drain_d","objects/manmade/common_decorations/ground_deco/wooden_drain/wooden_drain_d.cgf",0,"Yard"},
 {"wooden_drain_e","objects/manmade/common_decorations/ground_deco/wooden_drain/wooden_drain_e.cgf",0,"Yard"},
 {"curtain_on_the_wall","objects/manmade/common_decorations/interior_deco/curtain_on_the_wall.cgf",0,"Yard"},
 {"drawing_a","objects/manmade/common_decorations/interior_deco/drawing_a.cgf",0,"Yard"},
 {"drawing_b","objects/manmade/common_decorations/interior_deco/drawing_b.cgf",0,"Yard"},
 {"drawing_c","objects/manmade/common_decorations/interior_deco/drawing_c.cgf",0,"Yard"},
 {"drawing_d","objects/manmade/common_decorations/interior_deco/drawing_d.cgf",0,"Yard"},
 {"drawing_e","objects/manmade/common_decorations/interior_deco/drawing_e.cgf",0,"Yard"},
 {"drawing_f","objects/manmade/common_decorations/interior_deco/drawing_f.cgf",0,"Yard"},
 {"italian_court_tapestry","objects/manmade/common_decorations/interior_deco/italian_court_tapestry/italian_court_tapestry.cgf",0,"Yard"},
 {"miners_apron","objects/manmade/common_decorations/interior_deco/miners_apron.cgf",0,"Yard"},
 {"sedlec_curtain_a","objects/manmade/common_decorations/interior_deco/sedlec_curtain_a.cgf",0,"Yard"},
 {"sedlec_curtain_b","objects/manmade/common_decorations/interior_deco/sedlec_curtain_b.cgf",0,"Yard"},
 {"sedlec_curtain_c","objects/manmade/common_decorations/interior_deco/sedlec_curtain_c.cgf",0,"Yard"},
 {"tapestry_a","objects/manmade/common_decorations/interior_deco/tapestry_a.cgf",0,"Yard"},
 {"tapestry_b","objects/manmade/common_decorations/interior_deco/tapestry_b.cgf",0,"Yard"},
 {"wood_panels_a","objects/manmade/common_decorations/interior_deco/wood_panels_a.cgf",0,"Yard"},
 {"wooden_arc_a","objects/manmade/common_decorations/interior_deco/wooden_arc_a.cgf",0,"Yard"},
 {"wooden_arc_b","objects/manmade/common_decorations/interior_deco/wooden_arc_b.cgf",0,"Yard"},
 {"wreath_flowers","objects/manmade/common_decorations/interior_deco/wreath_flowers.cgf",0,"Yard"},
 {"clothes_hanger_a","objects/manmade/common_decorations/streets_deco/clothes_hanger_a.cgf",0,"Yard"},
 {"flag_holder_a","objects/manmade/common_decorations/streets_deco/flag_holder_a.cgf",0,"Yard"},
 {"guard_stone_wall_a","objects/manmade/common_decorations/streets_deco/guard_stone_wall_a.cgf",0,"Yard"},
 {"guard_stone_wall_b","objects/manmade/common_decorations/streets_deco/guard_stone_wall_b.cgf",0,"Yard"},
 {"guard_stone_wall_c","objects/manmade/common_decorations/streets_deco/guard_stone_wall_c.cgf",0,"Yard"},
 {"guard_stone_wall_d","objects/manmade/common_decorations/streets_deco/guard_stone_wall_d.cgf",0,"Yard"},
 {"gutter_city_a","objects/manmade/common_decorations/streets_deco/gutter_city_a.cgf",0,"Yard"},
 {"gutter_city_b","objects/manmade/common_decorations/streets_deco/gutter_city_b.cgf",0,"Yard"},
 {"sign_all_saints_tavern","objects/manmade/common_decorations/streets_deco/sign_all_saints_tavern.cgf",0,"Yard"},
 {"sign_ceiling_armorsmith","objects/manmade/common_decorations/streets_deco/sign_ceiling_armorsmith.cgf",0,"Yard"},
 {"sign_ceiling_baker","objects/manmade/common_decorations/streets_deco/sign_ceiling_baker.cgf",0,"Yard"},
 {"sign_ceiling_baths","objects/manmade/common_decorations/streets_deco/sign_ceiling_baths.cgf",0,"Yard"},
 {"sign_ceiling_baths_japan","objects/manmade/common_decorations/streets_deco/sign_ceiling_baths_japan.cgf",0,"Yard"},
 {"sign_ceiling_blacksmith","objects/manmade/common_decorations/streets_deco/sign_ceiling_blacksmith.cgf",0,"Yard"},
 {"sign_ceiling_board_fancy","objects/manmade/common_decorations/streets_deco/sign_ceiling_board_fancy.cgf",0,"Yard"},
 {"sign_ceiling_board_rustic","objects/manmade/common_decorations/streets_deco/sign_ceiling_board_rustic.cgf",0,"Yard"},
 {"sign_ceiling_butcher","objects/manmade/common_decorations/streets_deco/sign_ceiling_butcher.cgf",0,"Yard"},
 {"sign_ceiling_carpenter","objects/manmade/common_decorations/streets_deco/sign_ceiling_carpenter.cgf",0,"Yard"},
 {"sign_ceiling_cloth_fancy","objects/manmade/common_decorations/streets_deco/sign_ceiling_cloth_fancy.cgf",0,"Yard"},
 {"sign_ceiling_cobbler","objects/manmade/common_decorations/streets_deco/sign_ceiling_cobbler.cgf",0,"Yard"},
 {"sign_ceiling_draper","objects/manmade/common_decorations/streets_deco/sign_ceiling_draper.cgf",0,"Yard"},
 {"sign_ceiling_dyer","objects/manmade/common_decorations/streets_deco/sign_ceiling_dyer.cgf",0,"Yard"},
 {"sign_ceiling_greengrocer","objects/manmade/common_decorations/streets_deco/sign_ceiling_greengrocer.cgf",0,"Yard"},
 {"sign_ceiling_gunsmith","objects/manmade/common_decorations/streets_deco/sign_ceiling_gunsmith.cgf",0,"Yard"},
 {"sign_ceiling_hanger","objects/manmade/common_decorations/streets_deco/sign_ceiling_hanger.cgf",0,"Yard"},
 {"sign_ceiling_herbalist","objects/manmade/common_decorations/streets_deco/sign_ceiling_herbalist.cgf",0,"Yard"},
 {"sign_ceiling_horseseller","objects/manmade/common_decorations/streets_deco/sign_ceiling_horseseller.cgf",0,"Yard"},
 {"sign_ceiling_huntsman","objects/manmade/common_decorations/streets_deco/sign_ceiling_huntsman.cgf",0,"Yard"},
 {"sign_ceiling_merchant","objects/manmade/common_decorations/streets_deco/sign_ceiling_merchant.cgf",0,"Yard"},
 {"sign_ceiling_potter","objects/manmade/common_decorations/streets_deco/sign_ceiling_potter.cgf",0,"Yard"},
 {"sign_ceiling_saddler","objects/manmade/common_decorations/streets_deco/sign_ceiling_saddler.cgf",0,"Yard"},
 {"sign_ceiling_tanner","objects/manmade/common_decorations/streets_deco/sign_ceiling_tanner.cgf",0,"Yard"},
 {"sign_ceiling_tavernkeeper","objects/manmade/common_decorations/streets_deco/sign_ceiling_tavernkeeper.cgf",0,"Yard"},
 {"sign_ceiling_weaponsmith","objects/manmade/common_decorations/streets_deco/sign_ceiling_weaponsmith.cgf",0,"Yard"},
 {"sign_ceiling_wineseller","objects/manmade/common_decorations/streets_deco/sign_ceiling_wineseller.cgf",0,"Yard"},
 {"sign_certovka_inn","objects/manmade/common_decorations/streets_deco/sign_certovka_inn.cgf",0,"Yard"},
 {"sign_charles_emperor_tavern","objects/manmade/common_decorations/streets_deco/sign_charles_emperor_tavern.cgf",0,"Yard"},
 {"sign_dark_horse","objects/manmade/common_decorations/streets_deco/sign_dark_horse.cgf",0,"Yard"},
 {"sign_iron_eagle","objects/manmade/common_decorations/streets_deco/sign_iron_eagle.cgf",0,"Yard"},
 {"sign_king_salomons_tavern","objects/manmade/common_decorations/streets_deco/sign_king_salomons_tavern.cgf",0,"Yard"},
 {"sign_pritoky_inn","objects/manmade/common_decorations/streets_deco/sign_pritoky_inn.cgf",0,"Yard"},
 {"sign_st_anthony","objects/manmade/common_decorations/streets_deco/sign_st_anthony.cgf",0,"Yard"},
 {"sign_tavern_noose","objects/manmade/common_decorations/streets_deco/sign_tavern_noose.cgf",0,"Yard"},
 {"sign_tavern_the_hole","objects/manmade/common_decorations/streets_deco/sign_tavern_the_hole.cgf",0,"Yard"},
 {"sign_wall_armorsmith","objects/manmade/common_decorations/streets_deco/sign_wall_armorsmith.cgf",0,"Yard"},
 {"sign_wall_baker","objects/manmade/common_decorations/streets_deco/sign_wall_baker.cgf",0,"Yard"},
 {"sign_wall_baths","objects/manmade/common_decorations/streets_deco/sign_wall_baths.cgf",0,"Yard"},
 {"sign_wall_baths_japan","objects/manmade/common_decorations/streets_deco/sign_wall_baths_japan.cgf",0,"Yard"},
 {"sign_wall_blacksmith","objects/manmade/common_decorations/streets_deco/sign_wall_blacksmith.cgf",0,"Yard"},
 {"sign_wall_board_fancy","objects/manmade/common_decorations/streets_deco/sign_wall_board_fancy.cgf",0,"Yard"},
 {"sign_wall_board_rustic","objects/manmade/common_decorations/streets_deco/sign_wall_board_rustic.cgf",0,"Yard"},
 {"sign_wall_butcher","objects/manmade/common_decorations/streets_deco/sign_wall_butcher.cgf",0,"Yard"},
 {"sign_wall_carpenter","objects/manmade/common_decorations/streets_deco/sign_wall_carpenter.cgf",0,"Yard"},
 {"sign_wall_carpenter_b","objects/manmade/common_decorations/streets_deco/sign_wall_carpenter_b.cgf",0,"Yard"},
 {"sign_wall_cloth_fancy","objects/manmade/common_decorations/streets_deco/sign_wall_cloth_fancy.cgf",0,"Yard"},
 {"sign_wall_cobbler","objects/manmade/common_decorations/streets_deco/sign_wall_cobbler.cgf",0,"Yard"},
 {"sign_wall_draper","objects/manmade/common_decorations/streets_deco/sign_wall_draper.cgf",0,"Yard"},
 {"sign_wall_dyer","objects/manmade/common_decorations/streets_deco/sign_wall_dyer.cgf",0,"Yard"},
 {"sign_wall_greengrocer","objects/manmade/common_decorations/streets_deco/sign_wall_greengrocer.cgf",0,"Yard"},
 {"sign_wall_gunsmith","objects/manmade/common_decorations/streets_deco/sign_wall_gunsmith.cgf",0,"Yard"},
 {"sign_wall_hanger_fancy","objects/manmade/common_decorations/streets_deco/sign_wall_hanger_fancy.cgf",0,"Yard"},
 {"sign_wall_hanger_rustic","objects/manmade/common_decorations/streets_deco/sign_wall_hanger_rustic.cgf",0,"Yard"},
 {"sign_wall_herbalist","objects/manmade/common_decorations/streets_deco/sign_wall_herbalist.cgf",0,"Yard"},
 {"sign_wall_horseseller","objects/manmade/common_decorations/streets_deco/sign_wall_horseseller.cgf",0,"Yard"},
 {"sign_wall_huntsman","objects/manmade/common_decorations/streets_deco/sign_wall_huntsman.cgf",0,"Yard"},
 {"sign_wall_merchant","objects/manmade/common_decorations/streets_deco/sign_wall_merchant.cgf",0,"Yard"},
 {"sign_wall_potter","objects/manmade/common_decorations/streets_deco/sign_wall_potter.cgf",0,"Yard"},
 {"sign_wall_saddler","objects/manmade/common_decorations/streets_deco/sign_wall_saddler.cgf",0,"Yard"},
 {"sign_wall_tanner","objects/manmade/common_decorations/streets_deco/sign_wall_tanner.cgf",0,"Yard"},
 {"sign_wall_tavern_noose","objects/manmade/common_decorations/streets_deco/sign_wall_tavern_noose.cgf",0,"Yard"},
 {"sign_wall_tavernkeeper","objects/manmade/common_decorations/streets_deco/sign_wall_tavernkeeper.cgf",0,"Yard"},
 {"sign_wall_weaponsmith","objects/manmade/common_decorations/streets_deco/sign_wall_weaponsmith.cgf",0,"Yard"},
 {"sign_wall_wineseller","objects/manmade/common_decorations/streets_deco/sign_wall_wineseller.cgf",0,"Yard"},
 {"clothes_gloves","objects/manmade/task_specific_props/camping/clothes_gloves.cgf",0,"Yard"},
 {"clothes_pants","objects/manmade/task_specific_props/camping/clothes_pants.cgf",0,"Yard"},
 {"clothes_pile_a","objects/manmade/task_specific_props/camping/clothes_pile_a.cgf",0,"Yard"},
 {"clothes_pile_b","objects/manmade/task_specific_props/camping/clothes_pile_b.cgf",0,"Yard"},
 {"clothes_pile_c","objects/manmade/task_specific_props/camping/clothes_pile_c.cgf",0,"Yard"},
 {"clothes_shirt","objects/manmade/task_specific_props/camping/clothes_shirt.cgf",0,"Yard"},
 {"flint","objects/manmade/task_specific_props/camping/flint.cgf",0,"Yard"},
 {"ground_stash","objects/manmade/task_specific_props/camping/ground_stash.cgf",0,"Yard"},
 {"steel","objects/manmade/task_specific_props/camping/steel.cgf",0,"Yard"},
 {"stick_for_fish","objects/manmade/task_specific_props/camping/stick_for_fish.cgf",0,"Yard"},
 {"beehive_a","objects/manmade/task_specific_props/farming/animal_husbandry/beekeeping/beehive_a.cgf",0,"Yard"},
 {"beehive_b","objects/manmade/task_specific_props/farming/animal_husbandry/beekeeping/beehive_b.cgf",0,"Yard"},
 {"beehive_c","objects/manmade/task_specific_props/farming/animal_husbandry/beekeeping/beehive_c.cgf",0,"Yard"},
 {"beehive_d","objects/manmade/task_specific_props/farming/animal_husbandry/beekeeping/beehive_d.cgf",0,"Yard"},
 {"beehive_e","objects/manmade/task_specific_props/farming/animal_husbandry/beekeeping/beehive_e.cgf",0,"Yard"},
 {"beehive_f","objects/manmade/task_specific_props/farming/animal_husbandry/beekeeping/beehive_f.cgf",0,"Yard"},
 {"beehive_g","objects/manmade/task_specific_props/farming/animal_husbandry/beekeeping/beehive_g.cgf",0,"Yard"},
 {"beehive_h","objects/manmade/task_specific_props/farming/animal_husbandry/beekeeping/beehive_h.cgf",0,"Yard"},
 {"beehive_rack","objects/manmade/task_specific_props/farming/animal_husbandry/beekeeping/beehive_rack.cgf",0,"Yard"},
 {"beehive_shed_a","objects/manmade/task_specific_props/farming/animal_husbandry/beekeeping/beehive_shed_a.cgf",0,"Yard"},
 {"honeycomb","objects/manmade/task_specific_props/farming/animal_husbandry/beekeeping/honeycomb.cgf",0,"Yard"},
 {"drink_troughs_a","objects/manmade/task_specific_props/farming/animal_husbandry/drink_troughs_a.cgf",0,"Yard"},
 {"drink_troughs_b","objects/manmade/task_specific_props/farming/animal_husbandry/drink_troughs_b.cgf",0,"Yard"},
 {"drink_troughs_c","objects/manmade/task_specific_props/farming/animal_husbandry/drink_troughs_c.cgf",0,"Yard"},
 {"drink_troughs_d","objects/manmade/task_specific_props/farming/animal_husbandry/drink_troughs_d.cgf",0,"Yard"},
 {"hoofpick","objects/manmade/task_specific_props/farming/animal_husbandry/hoofpick.cgf",0,"Yard"},
 {"horse_curry_comb","objects/manmade/task_specific_props/farming/animal_husbandry/horse_curry_comb.cgf",0,"Yard"},
 {"horse_post_tree","objects/manmade/task_specific_props/farming/animal_husbandry/horse_post_tree.cgf",0,"Yard"},
 {"trough_pig_feed","objects/manmade/task_specific_props/farming/animal_husbandry/trough_pig_feed.cgf",0,"Yard"},
 {"flail","objects/manmade/task_specific_props/farming/horticulture/flail.cgf",0,"Yard"},
 {"gardenfork","objects/manmade/task_specific_props/farming/horticulture/gardenfork.cgf",0,"Yard"},
 {"harrow","objects/manmade/task_specific_props/farming/horticulture/harrow.cgf",0,"Yard"},
 {"hoe","objects/manmade/task_specific_props/farming/horticulture/hoe.cgf",0,"Yard"},
 {"plow","objects/manmade/task_specific_props/farming/horticulture/plow.cgf",0,"Yard"},
 {"rake","objects/manmade/task_specific_props/farming/horticulture/rake.cgf",0,"Yard"},
 {"scarecrow","objects/manmade/task_specific_props/farming/horticulture/scarecrow.cgf",0,"Yard"},
 {"scythe","objects/manmade/task_specific_props/farming/horticulture/scythe.cgf",0,"Yard"},
 {"sickle","objects/manmade/task_specific_props/farming/horticulture/sickle.cgf",0,"Yard"},
 {"broom","objects/manmade/task_specific_props/household/cleaning/broom.cgf",0,"Yard"},
 {"rag_cleaning","objects/manmade/task_specific_props/household/cleaning/rag_cleaning.cgf",0,"Yard"},
 {"scrub_brush","objects/manmade/task_specific_props/household/cleaning/scrub_brush.cgf",0,"Yard"},
 {"board_a","objects/manmade/task_specific_props/household/cooking_eating/boards/board_a.cgf",0,"Yard"},
 {"bowl_a","objects/manmade/task_specific_props/household/cooking_eating/bowls/bowl_a.cgf",0,"Yard"},
 {"bowl_b","objects/manmade/task_specific_props/household/cooking_eating/bowls/bowl_b.cgf",0,"Yard"},
 {"bowl_c","objects/manmade/task_specific_props/household/cooking_eating/bowls/bowl_c.cgf",0,"Yard"},
 {"bowl_copper_a","objects/manmade/task_specific_props/household/cooking_eating/bowls/bowl_copper_a.cgf",0,"Yard"},
 {"bowl_copper_b","objects/manmade/task_specific_props/household/cooking_eating/bowls/bowl_copper_b.cgf",0,"Yard"},
 {"bowl_d","objects/manmade/task_specific_props/household/cooking_eating/bowls/bowl_d.cgf",0,"Yard"},
 {"bowl_e","objects/manmade/task_specific_props/household/cooking_eating/bowls/bowl_e.cgf",0,"Yard"},
 {"bowl_f","objects/manmade/task_specific_props/household/cooking_eating/bowls/bowl_f.cgf",0,"Yard"},
 {"bowl_g","objects/manmade/task_specific_props/household/cooking_eating/bowls/bowl_g.cgf",0,"Yard"},
 {"cup_a","objects/manmade/task_specific_props/household/cooking_eating/cups/cup_a.cgf",0,"Yard"},
 {"cup_b","objects/manmade/task_specific_props/household/cooking_eating/cups/cup_b.cgf",0,"Yard"},
 {"cup_c","objects/manmade/task_specific_props/household/cooking_eating/cups/cup_c.cgf",0,"Yard"},
 {"cup_tin_a","objects/manmade/task_specific_props/household/cooking_eating/cups/cup_tin_a.cgf",0,"Yard"},
 {"cup_tin_b","objects/manmade/task_specific_props/household/cooking_eating/cups/cup_tin_b.cgf",0,"Yard"},
 {"demijohn_a","objects/manmade/task_specific_props/household/cooking_eating/demijohns/demijohn_a.cgf",0,"Yard"},
 {"demijohn_a_nocork","objects/manmade/task_specific_props/household/cooking_eating/demijohns/demijohn_a_nocork.cgf",0,"Yard"},
 {"demijohn_b","objects/manmade/task_specific_props/household/cooking_eating/demijohns/demijohn_b.cgf",0,"Yard"},
 {"dose_a","objects/manmade/task_specific_props/household/cooking_eating/doses/dose_a.cgf",0,"Yard"},
 {"dose_b","objects/manmade/task_specific_props/household/cooking_eating/doses/dose_b.cgf",0,"Yard"},
 {"fork_eating","objects/manmade/task_specific_props/household/cooking_eating/eating_tools/fork_eating.cgf",0,"Yard"},
 {"knife_eating","objects/manmade/task_specific_props/household/cooking_eating/eating_tools/knife_eating.cgf",0,"Yard"},
 {"silver_spoon","objects/manmade/task_specific_props/household/cooking_eating/eating_tools/silver_spoon.cgf",0,"Yard"},
 {"wooden_scoop","objects/manmade/task_specific_props/household/cooking_eating/eating_tools/wooden_scoop.cgf",0,"Yard"},
 {"wooden_spoon","objects/manmade/task_specific_props/household/cooking_eating/eating_tools/wooden_spoon.cgf",0,"Yard"},
 {"wooden_spoon_beans","objects/manmade/task_specific_props/household/cooking_eating/eating_tools/wooden_spoon_beans.cgf",0,"Yard"},
 {"wooden_spoon_clear","objects/manmade/task_specific_props/household/cooking_eating/eating_tools/wooden_spoon_clear.cgf",0,"Yard"},
 {"wooden_spoon_full","objects/manmade/task_specific_props/household/cooking_eating/eating_tools/wooden_spoon_full.cgf",0,"Yard"},
 {"herbs_rosmarinus","objects/manmade/task_specific_props/household/cooking_eating/herbs/herbs_rosmarinus.cgf",0,"Yard"},
 {"jug_a_mead","objects/manmade/task_specific_props/household/cooking_eating/jugs/jug_a_mead.cgf",0,"Yard"},
 {"jug_b","objects/manmade/task_specific_props/household/cooking_eating/jugs/jug_b.cgf",0,"Yard"},
 {"jug_b_mead","objects/manmade/task_specific_props/household/cooking_eating/jugs/jug_b_mead.cgf",0,"Yard"},
 {"jug_c_mead","objects/manmade/task_specific_props/household/cooking_eating/jugs/jug_c_mead.cgf",0,"Yard"},
 {"jug_d","objects/manmade/task_specific_props/household/cooking_eating/jugs/jug_d.cgf",0,"Yard"},
 {"jug_e","objects/manmade/task_specific_props/household/cooking_eating/jugs/jug_e.cgf",0,"Yard"},
 {"jug_f","objects/manmade/task_specific_props/household/cooking_eating/jugs/jug_f.cgf",0,"Yard"},
 {"jug_g_lid","objects/manmade/task_specific_props/household/cooking_eating/jugs/jug_g_lid.cgf",0,"Yard"},
 {"jug_g_milk","objects/manmade/task_specific_props/household/cooking_eating/jugs/jug_g_milk.cgf",0,"Yard"},
 {"jug_h","objects/manmade/task_specific_props/household/cooking_eating/jugs/jug_h.cgf",0,"Yard"},
 {"jug_i","objects/manmade/task_specific_props/household/cooking_eating/jugs/jug_i.cgf",0,"Yard"},
 {"jug_i_lid","objects/manmade/task_specific_props/household/cooking_eating/jugs/jug_i_lid.cgf",0,"Yard"},
 {"jug_metal_a","objects/manmade/task_specific_props/household/cooking_eating/jugs/jug_metal_a.cgf",0,"Yard"},
 {"jug_pewter","objects/manmade/task_specific_props/household/cooking_eating/jugs/jug_pewter.cgf",0,"Yard"},
 {"jug_pewter_small_copper","objects/manmade/task_specific_props/household/cooking_eating/jugs/jug_pewter_small_copper.cgf",0,"Yard"},
 {"jug_pewter_small_tin","objects/manmade/task_specific_props/household/cooking_eating/jugs/jug_pewter_small_tin.cgf",0,"Yard"},
 {"jug_wine","objects/manmade/task_specific_props/household/cooking_eating/jugs/jug_wine.cgf",0,"Yard"},
 {"jug_wine_broader","objects/manmade/task_specific_props/household/cooking_eating/jugs/jug_wine_broader.cgf",0,"Yard"},
 {"tin_jug_01","objects/manmade/task_specific_props/household/cooking_eating/jugs/tin_jug_01.cgf",0,"Yard"},
 {"tin_jug_02","objects/manmade/task_specific_props/household/cooking_eating/jugs/tin_jug_02.cgf",0,"Yard"},
 {"kettle_a","objects/manmade/task_specific_props/household/cooking_eating/kettles/kettle_a.cgf",0,"Yard"},
 {"kettle_a_goulash","objects/manmade/task_specific_props/household/cooking_eating/kettles/kettle_a_goulash.cgf",0,"Yard"},
 {"kettle_a_goulash_half_full","objects/manmade/task_specific_props/household/cooking_eating/kettles/kettle_a_goulash_half_full.cgf",0,"Yard"},
 {"kettle_a_lentil","objects/manmade/task_specific_props/household/cooking_eating/kettles/kettle_a_lentil.cgf",0,"Yard"},
 {"kettle_a_lentil_half_full","objects/manmade/task_specific_props/household/cooking_eating/kettles/kettle_a_lentil_half_full.cgf",0,"Yard"},
 {"kettle_a_lentil_mash","objects/manmade/task_specific_props/household/cooking_eating/kettles/kettle_a_lentil_mash.cgf",0,"Yard"},
 {"kettle_a_soup","objects/manmade/task_specific_props/household/cooking_eating/kettles/kettle_a_soup.cgf",0,"Yard"},
 {"kettle_a_soup_half_full","objects/manmade/task_specific_props/household/cooking_eating/kettles/kettle_a_soup_half_full.cgf",0,"Yard"},
 {"kettle_a_standing","objects/manmade/task_specific_props/household/cooking_eating/kettles/kettle_a_standing.cgf",0,"Yard"},
 {"kettle_a_standing_goulash","objects/manmade/task_specific_props/household/cooking_eating/kettles/kettle_a_standing_goulash.cgf",0,"Yard"},
 {"kettle_a_standing_goulash_half_full","objects/manmade/task_specific_props/household/cooking_eating/kettles/kettle_a_standing_goulash_half_full.cgf",0,"Yard"},
 {"kettle_a_standing_lentil","objects/manmade/task_specific_props/household/cooking_eating/kettles/kettle_a_standing_lentil.cgf",0,"Yard"},
 {"kettle_a_standing_lentil_half_full","objects/manmade/task_specific_props/household/cooking_eating/kettles/kettle_a_standing_lentil_half_full.cgf",0,"Yard"},
 {"kettle_a_standing_soup","objects/manmade/task_specific_props/household/cooking_eating/kettles/kettle_a_standing_soup.cgf",0,"Yard"},
 {"kettle_a_standing_soup_half_full","objects/manmade/task_specific_props/household/cooking_eating/kettles/kettle_a_standing_soup_half_full.cgf",0,"Yard"},
 {"kettle_hooking_a","objects/manmade/task_specific_props/household/cooking_eating/kettles/kettle_hooking_a.cgf",0,"Yard"},
 {"ladle_a","objects/manmade/task_specific_props/household/cooking_eating/ladles/ladle_a.cgf",0,"Yard"},
 {"ladle_b","objects/manmade/task_specific_props/household/cooking_eating/ladles/ladle_b.cgf",0,"Yard"},
 {"pan_a","objects/manmade/task_specific_props/household/cooking_eating/pans/pan_a.cgf",0,"Yard"},
 {"pan_b","objects/manmade/task_specific_props/household/cooking_eating/pans/pan_b.cgf",0,"Yard"},
 {"pan_c","objects/manmade/task_specific_props/household/cooking_eating/pans/pan_c.cgf",0,"Yard"},
 {"pan_d","objects/manmade/task_specific_props/household/cooking_eating/pans/pan_d.cgf",0,"Yard"},
 {"plate_a","objects/manmade/task_specific_props/household/cooking_eating/plates/plate_a.cgf",0,"Yard"},
 {"plate_b","objects/manmade/task_specific_props/household/cooking_eating/plates/plate_b.cgf",0,"Yard"},
 {"plate_copper_a","objects/manmade/task_specific_props/household/cooking_eating/plates/plate_copper_a.cgf",0,"Yard"},
 {"plate_metal_a","objects/manmade/task_specific_props/household/cooking_eating/plates/plate_metal_a.cgf",0,"Yard"},
 {"plate_tin_a","objects/manmade/task_specific_props/household/cooking_eating/plates/plate_tin_a.cgf",0,"Yard"},
 {"plate_tin_b","objects/manmade/task_specific_props/household/cooking_eating/plates/plate_tin_b.cgf",0,"Yard"},
 {"scuttle_a","objects/manmade/task_specific_props/household/cooking_eating/scuttles/scuttle_a.cgf",0,"Yard"},
 {"scuttle_a_hanging","objects/manmade/task_specific_props/household/cooking_eating/scuttles/scuttle_a_hanging.cgf",0,"Yard"},
 {"spit","objects/manmade/task_specific_props/household/cooking_eating/spits/spit.cgf",0,"Yard"},
 {"tankard_a","objects/manmade/task_specific_props/household/cooking_eating/tankards/tankard_a.cgf",0,"Yard"},
 {"tankard_b","objects/manmade/task_specific_props/household/cooking_eating/tankards/tankard_b.cgf",0,"Yard"},
 {"tankard_c","objects/manmade/task_specific_props/household/cooking_eating/tankards/tankard_c.cgf",0,"Yard"},
 {"tankard_d","objects/manmade/task_specific_props/household/cooking_eating/tankards/tankard_d.cgf",0,"Yard"},
 {"tankard_povaleci","objects/manmade/task_specific_props/household/cooking_eating/tankards/tankard_povaleci.cgf",0,"Yard"},
 {"wood_tankard","objects/manmade/task_specific_props/household/cooking_eating/tankards/wood_tankard.cgf",0,"Yard"},
 {"vase_a","objects/manmade/task_specific_props/household/cooking_eating/vases/vase_a.cgf",0,"Yard"},
 {"vase_b","objects/manmade/task_specific_props/household/cooking_eating/vases/vase_b.cgf",0,"Yard"},
 {"vase_c","objects/manmade/task_specific_props/household/cooking_eating/vases/vase_c.cgf",0,"Yard"},
 {"vase_d","objects/manmade/task_specific_props/household/cooking_eating/vases/vase_d.cgf",0,"Yard"},
 {"vase_e","objects/manmade/task_specific_props/household/cooking_eating/vases/vase_e.cgf",0,"Yard"},
 {"vase_f","objects/manmade/task_specific_props/household/cooking_eating/vases/vase_f.cgf",0,"Yard"},
 {"basket_a_woodblocks","objects/manmade/task_specific_props/household/firewood/basket_a_woodblocks.cgf",0,"Yard"},
 {"basket_a_woodblocks_half_full","objects/manmade/task_specific_props/household/firewood/basket_a_woodblocks_half_full.cgf",0,"Yard"},
 {"basket_a_woodchips","objects/manmade/task_specific_props/household/firewood/basket_a_woodchips.cgf",0,"Yard"},
 {"basket_a_woodchips_half_full","objects/manmade/task_specific_props/household/firewood/basket_a_woodchips_half_full.cgf",0,"Yard"},
 {"basket_a_woodsticks","objects/manmade/task_specific_props/household/firewood/basket_a_woodsticks.cgf",0,"Yard"},
 {"basket_a_woodsticks_half_full","objects/manmade/task_specific_props/household/firewood/basket_a_woodsticks_half_full.cgf",0,"Yard"},
 {"branch_a","objects/manmade/task_specific_props/household/firewood/branches/branch_a.cgf",0,"Yard"},
 {"branch_a_long","objects/manmade/task_specific_props/household/firewood/branches/branch_a_long.cgf",0,"Yard"},
 {"branches_a","objects/manmade/task_specific_props/household/firewood/branches/branches_a.cgf",0,"Yard"},
 {"branches_b","objects/manmade/task_specific_props/household/firewood/branches/branches_b.cgf",0,"Yard"},
 {"branches_c","objects/manmade/task_specific_props/household/firewood/branches/branches_c.cgf",0,"Yard"},
 {"branches_d","objects/manmade/task_specific_props/household/firewood/branches/branches_d.cgf",0,"Yard"},
 {"branches_naked_a","objects/manmade/task_specific_props/household/firewood/branches/branches_naked_a.cgf",0,"Yard"},
 {"branches_naked_b","objects/manmade/task_specific_props/household/firewood/branches/branches_naked_b.cgf",0,"Yard"},
 {"branches_naked_c","objects/manmade/task_specific_props/household/firewood/branches/branches_naked_c.cgf",0,"Yard"},
 {"branches_naked_d","objects/manmade/task_specific_props/household/firewood/branches/branches_naked_d.cgf",0,"Yard"},
 {"branches_to_hand","objects/manmade/task_specific_props/household/firewood/branches/branches_to_hand.cgf",0,"Yard"},
 {"firewood_branches_a","objects/manmade/task_specific_props/household/firewood/branches/firewood_branches_a.cgf",0,"Yard"},
 {"firewood_chips_a","objects/manmade/task_specific_props/household/firewood/firewood_chips_a.cgf",0,"Yard"},
 {"firewood_chips_b","objects/manmade/task_specific_props/household/firewood/firewood_chips_b.cgf",0,"Yard"},
 {"firewood_chips_basket_a","objects/manmade/task_specific_props/household/firewood/firewood_chips_basket_a.cgf",0,"Yard"},
 {"firewood_chips_basket_b","objects/manmade/task_specific_props/household/firewood/firewood_chips_basket_b.cgf",0,"Yard"},
 {"firewood_chips_c","objects/manmade/task_specific_props/household/firewood/firewood_chips_c.cgf",0,"Yard"},
 {"firewood_chips_hand","objects/manmade/task_specific_props/household/firewood/firewood_chips_hand.cgf",0,"Yard"},
 {"firewood_chips_single","objects/manmade/task_specific_props/household/firewood/firewood_chips_single.cgf",0,"Yard"},
 {"firewood_chopped_a","objects/manmade/task_specific_props/household/firewood/firewood_chopped_a.cgf",0,"Yard"},
 {"firewood_chopped_b","objects/manmade/task_specific_props/household/firewood/firewood_chopped_b.cgf",0,"Yard"},
 {"firewood_chopped_c","objects/manmade/task_specific_props/household/firewood/firewood_chopped_c.cgf",0,"Yard"},
 {"firewood_chopped_covered","objects/manmade/task_specific_props/household/firewood/firewood_chopped_covered.cgf",0,"Yard"},
 {"firewood_chopped_d","objects/manmade/task_specific_props/household/firewood/firewood_chopped_d.cgf",0,"Yard"},
 {"firewood_chopped_e","objects/manmade/task_specific_props/household/firewood/firewood_chopped_e.cgf",0,"Yard"},
 {"firewood_chopped_f","objects/manmade/task_specific_props/household/firewood/firewood_chopped_f.cgf",0,"Yard"},
 {"firewood_chopped_g","objects/manmade/task_specific_props/household/firewood/firewood_chopped_g.cgf",0,"Yard"},
 {"firewood_hand_1pc","objects/manmade/task_specific_props/household/firewood/firewood_hand_1pc.cgf",0,"Yard"},
 {"firewood_hand_1pc_full","objects/manmade/task_specific_props/household/firewood/firewood_hand_1pc_full.cgf",0,"Yard"},
 {"firewood_hand_2pc","objects/manmade/task_specific_props/household/firewood/firewood_hand_2pc.cgf",0,"Yard"},
 {"firewood_hand_3pc","objects/manmade/task_specific_props/household/firewood/firewood_hand_3pc.cgf",0,"Yard"},
 {"firewood_logs_basket_decorative","objects/manmade/task_specific_props/household/firewood/firewood_logs_basket_decorative.cgf",0,"Yard"},
 {"firewood_logs_long_a","objects/manmade/task_specific_props/household/firewood/firewood_logs_long_a.cgf",0,"Yard"},
 {"firewood_logs_long_b","objects/manmade/task_specific_props/household/firewood/firewood_logs_long_b.cgf",0,"Yard"},
 {"firewood_logs_long_single_a","objects/manmade/task_specific_props/household/firewood/firewood_logs_long_single_a.cgf",0,"Yard"},
 {"firewood_logs_long_single_b","objects/manmade/task_specific_props/household/firewood/firewood_logs_long_single_b.cgf",0,"Yard"},
 {"firewood_logs_short_a","objects/manmade/task_specific_props/household/firewood/firewood_logs_short_a.cgf",0,"Yard"},
 {"firewood_logs_short_b","objects/manmade/task_specific_props/household/firewood/firewood_logs_short_b.cgf",0,"Yard"},
 {"firewood_logs_short_c","objects/manmade/task_specific_props/household/firewood/firewood_logs_short_c.cgf",0,"Yard"},
 {"firewood_logs_short_d","objects/manmade/task_specific_props/household/firewood/firewood_logs_short_d.cgf",0,"Yard"},
 {"firewood_logs_short_prefab","objects/manmade/task_specific_props/household/firewood/firewood_logs_short_prefab.cgf",0,"Yard"},
 {"firewood_logs_short_single_a","objects/manmade/task_specific_props/household/firewood/firewood_logs_short_single_a.cgf",0,"Yard"},
 {"firewood_logs_short_single_b","objects/manmade/task_specific_props/household/firewood/firewood_logs_short_single_b.cgf",0,"Yard"},
 {"firewood_pile_a","objects/manmade/task_specific_props/household/firewood/firewood_pile_a.cgf",0,"Yard"},
 {"log_cut","objects/manmade/task_specific_props/household/firewood/log_cut.cgf",0,"Yard"},
 {"log_cut_half","objects/manmade/task_specific_props/household/firewood/log_cut_half.cgf",0,"Yard"},
 {"log_quarter","objects/manmade/task_specific_props/household/firewood/log_quarter.cgf",0,"Yard"},
 {"laundry_line_clothes_a","objects/manmade/task_specific_props/household/laundry/laundry_line_clothes_a.cgf",0,"Yard"},
 {"laundry_line_clothes_b","objects/manmade/task_specific_props/household/laundry/laundry_line_clothes_b.cgf",0,"Yard"},
 {"laundry_line_clothes_single_a","objects/manmade/task_specific_props/household/laundry/laundry_line_clothes_single_a.cgf",0,"Yard"},
 {"laundry_line_clothes_single_b","objects/manmade/task_specific_props/household/laundry/laundry_line_clothes_single_b.cgf",0,"Yard"},
 {"laundry_line_clothes_single_c","objects/manmade/task_specific_props/household/laundry/laundry_line_clothes_single_c.cgf",0,"Yard"},
 {"laundry_line_clothes_single_d","objects/manmade/task_specific_props/household/laundry/laundry_line_clothes_single_d.cgf",0,"Yard"},
 {"laundry_line_rags_a","objects/manmade/task_specific_props/household/laundry/laundry_line_rags_a.cgf",0,"Yard"},
 {"laundry_line_rope","objects/manmade/task_specific_props/household/laundry/laundry_line_rope.cgf",0,"Yard"},
 {"laundry_line_rope_b","objects/manmade/task_specific_props/household/laundry/laundry_line_rope_b.cgf",0,"Yard"},
 {"laundry_line_standing","objects/manmade/task_specific_props/household/laundry/laundry_line_standing.cgf",0,"Yard"},
 {"laundry_line_standing_b","objects/manmade/task_specific_props/household/laundry/laundry_line_standing_b.cgf",0,"Yard"},
 {"laundry_line_standing_tripod","objects/manmade/task_specific_props/household/laundry/laundry_line_standing_tripod.cgf",0,"Yard"},
 {"laundry_sheets_a","objects/manmade/task_specific_props/household/laundry/laundry_sheets_a.cgf",0,"Yard"},
 {"laundry_sheets_b","objects/manmade/task_specific_props/household/laundry/laundry_sheets_b.cgf",0,"Yard"},
 {"laundry_bundle","objects/manmade/task_specific_props/household/washing/laundry_bundle.cgf",0,"Yard"},
 {"smacker_a","objects/manmade/task_specific_props/household/washing/smacker_a.cgf",0,"Yard"},
 {"washing_pier","objects/manmade/task_specific_props/household/washing/washing_pier.cgf",0,"Yard"},
 {"washing_stone","objects/manmade/task_specific_props/household/washing/washing_stone.cgf",0,"Yard"},
 {"barrow_a","objects/manmade/vehicles/barrows/barrow_a.cgf",0,"Yard"},
 {"barrow_b","objects/manmade/vehicles/barrows/barrow_b.cgf",0,"Yard"},
 {"barrow_c","objects/manmade/vehicles/barrows/barrow_c.cgf",0,"Yard"},
 {"barrow_d","objects/manmade/vehicles/barrows/barrow_d.cgf",0,"Yard"},
 {"barrow_d_hay","objects/manmade/vehicles/barrows/barrow_d_hay.cgf",0,"Yard"},
 {"cart_a","objects/manmade/vehicles/carts/cart_a.cgf",0,"Yard"},
 {"cart_b","objects/manmade/vehicles/carts/cart_b.cgf",0,"Yard"},
 {"cart_b_front_part","objects/manmade/vehicles/carts/cart_b_front_part.cgf",0,"Yard"},
 {"cart_b_wheel_left","objects/manmade/vehicles/carts/cart_b_wheel_left.cgf",0,"Yard"},
 {"cart_b_wheel_right","objects/manmade/vehicles/carts/cart_b_wheel_right.cgf",0,"Yard"},
 {"cart_c","objects/manmade/vehicles/carts/cart_c.cgf",0,"Yard"},
 {"cart_d","objects/manmade/vehicles/carts/cart_d.cgf",0,"Yard"},
 {"cart_e","objects/manmade/vehicles/carts/cart_e.cgf",0,"Yard"},
 {"cart_wheel_a","objects/manmade/vehicles/carts/cart_wheel_a.cgf",0,"Yard"},
 {"cart_wheel_b","objects/manmade/vehicles/carts/cart_wheel_b.cgf",0,"Yard"},
 {"abies_alba_forest_a","objects/natural/vegetation/trees/normal_trees/abies_alba/abies_alba_forest_a.cgf",0,"Trees"},
 {"abies_alba_forest_b","objects/natural/vegetation/trees/normal_trees/abies_alba/abies_alba_forest_b.cgf",0,"Trees"},
 {"abies_alba_forest_c","objects/natural/vegetation/trees/normal_trees/abies_alba/abies_alba_forest_c.cgf",0,"Trees"},
 {"abies_alba_mid_a","objects/natural/vegetation/trees/normal_trees/abies_alba/abies_alba_mid_a.cgf",0,"Trees"},
 {"abies_alba_small_a","objects/natural/vegetation/trees/normal_trees/abies_alba/abies_alba_small_a.cgf",0,"Trees"},
 {"abies_alba_standalone_a","objects/natural/vegetation/trees/normal_trees/abies_alba/abies_alba_standalone_a.cgf",0,"Trees"},
 {"abies_alba_standalone_b","objects/natural/vegetation/trees/normal_trees/abies_alba/abies_alba_standalone_b.cgf",0,"Trees"},
 {"abies_alba_undergrowth_a","objects/natural/vegetation/trees/normal_trees/abies_alba/abies_alba_undergrowth_a.cgf",0,"Trees"},
 {"abies_alba_undergrowth_b","objects/natural/vegetation/trees/normal_trees/abies_alba/abies_alba_undergrowth_b.cgf",0,"Trees"},
 {"abies_alba_undergrowth_c","objects/natural/vegetation/trees/normal_trees/abies_alba/abies_alba_undergrowth_c.cgf",0,"Trees"},
 {"betula_pendula_a","objects/natural/vegetation/trees/normal_trees/betula_pendula/betula_pendula_a.cgf",0,"Trees"},
 {"betula_pendula_b","objects/natural/vegetation/trees/normal_trees/betula_pendula/betula_pendula_b.cgf",0,"Trees"},
 {"betula_pendula_c","objects/natural/vegetation/trees/normal_trees/betula_pendula/betula_pendula_c.cgf",0,"Trees"},
 {"betula_pendula_d","objects/natural/vegetation/trees/normal_trees/betula_pendula/betula_pendula_d.cgf",0,"Trees"},
 {"betula_pendula_e","objects/natural/vegetation/trees/normal_trees/betula_pendula/betula_pendula_e.cgf",0,"Trees"},
 {"betula_pendula_f","objects/natural/vegetation/trees/normal_trees/betula_pendula/betula_pendula_f.cgf",0,"Trees"},
 {"betula_pendula_g","objects/natural/vegetation/trees/normal_trees/betula_pendula/betula_pendula_g.cgf",0,"Trees"},
 {"betula_pendula_h","objects/natural/vegetation/trees/normal_trees/betula_pendula/betula_pendula_h.cgf",0,"Trees"},
 {"betula_pendula_i","objects/natural/vegetation/trees/normal_trees/betula_pendula/betula_pendula_i.cgf",0,"Trees"},
 {"fagus_sylvatica_a","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_a.cgf",0,"Trees"},
 {"fagus_sylvatica_b","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_b.cgf",0,"Trees"},
 {"fagus_sylvatica_c","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_c.cgf",0,"Trees"},
 {"fagus_sylvatica_coppiced_a","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_coppiced_a.cgf",0,"Trees"},
 {"fagus_sylvatica_coppiced_b","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_coppiced_b.cgf",0,"Trees"},
 {"fagus_sylvatica_coppiced_c","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_coppiced_c.cgf",0,"Trees"},
 {"fagus_sylvatica_coppiced_d","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_coppiced_d.cgf",0,"Trees"},
 {"fagus_sylvatica_coppiced_e","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_coppiced_e.cgf",0,"Trees"},
 {"fagus_sylvatica_coppiced_f","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_coppiced_f.cgf",0,"Trees"},
 {"fagus_sylvatica_coppiced_g","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_coppiced_g.cgf",0,"Trees"},
 {"fagus_sylvatica_d","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_d.cgf",0,"Trees"},
 {"fagus_sylvatica_e","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_e.cgf",0,"Trees"},
 {"fagus_sylvatica_mid_a","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_mid_a.cgf",0,"Trees"},
 {"fagus_sylvatica_mid_b","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_mid_b.cgf",0,"Trees"},
 {"fagus_sylvatica_mid_c","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_mid_c.cgf",0,"Trees"},
 {"fagus_sylvatica_s_a","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_s_a.cgf",0,"Trees"},
 {"fagus_sylvatica_s_b","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_s_b.cgf",0,"Trees"},
 {"fagus_sylvatica_s_c","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_s_c.cgf",0,"Trees"},
 {"fagus_sylvatica_short_a","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_short_a.cgf",0,"Trees"},
 {"fagus_sylvatica_short_b","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_short_b.cgf",0,"Trees"},
 {"fagus_sylvatica_short_c","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_short_c.cgf",0,"Trees"},
 {"fagus_sylvatica_short_d","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_short_d.cgf",0,"Trees"},
 {"fagus_sylvatica_short_e","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_short_e.cgf",0,"Trees"},
 {"fagus_sylvatica_short_f","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_short_f.cgf",0,"Trees"},
 {"fagus_sylvatica_short_g","objects/natural/vegetation/trees/normal_trees/fagus_sylvatica/fagus_sylvatica_short_g.cgf",0,"Trees"},
 {"malus_sylvestris_a","objects/natural/vegetation/trees/normal_trees/malus/malus_sylvestris_a.cgf",0,"Trees"},
 {"malus_sylvestris_b","objects/natural/vegetation/trees/normal_trees/malus/malus_sylvestris_b.cgf",0,"Trees"},
 {"malus_sylvestris_c","objects/natural/vegetation/trees/normal_trees/malus/malus_sylvestris_c.cgf",0,"Trees"},
 {"malus_sylvestris_d","objects/natural/vegetation/trees/normal_trees/malus/malus_sylvestris_d.cgf",0,"Trees"},
 {"malus_sylvestris_e","objects/natural/vegetation/trees/normal_trees/malus/malus_sylvestris_e.cgf",0,"Trees"},
 {"marsh_betula_pendula_a","objects/natural/vegetation/trees/normal_trees/marsh_trees/marsh_betula_pendula_a.cgf",0,"Trees"},
 {"marsh_betula_pendula_b","objects/natural/vegetation/trees/normal_trees/marsh_trees/marsh_betula_pendula_b.cgf",0,"Trees"},
 {"marsh_betula_pendula_c","objects/natural/vegetation/trees/normal_trees/marsh_trees/marsh_betula_pendula_c.cgf",0,"Trees"},
 {"marsh_salix_alba_a","objects/natural/vegetation/trees/normal_trees/marsh_trees/marsh_salix_alba_a.cgf",0,"Trees"},
 {"marsh_salix_alba_b","objects/natural/vegetation/trees/normal_trees/marsh_trees/marsh_salix_alba_b.cgf",0,"Trees"},
 {"marsh_salix_alba_c","objects/natural/vegetation/trees/normal_trees/marsh_trees/marsh_salix_alba_c.cgf",0,"Trees"},
 {"marsh_sticks_a","objects/natural/vegetation/trees/normal_trees/marsh_trees/marsh_sticks_a.cgf",0,"Trees"},
 {"marsh_sticks_b","objects/natural/vegetation/trees/normal_trees/marsh_trees/marsh_sticks_b.cgf",0,"Trees"},
 {"marsh_sticks_c","objects/natural/vegetation/trees/normal_trees/marsh_trees/marsh_sticks_c.cgf",0,"Trees"},
 {"marsh_tree_d_wet","objects/natural/vegetation/trees/normal_trees/marsh_trees/marsh_tree_d_wet.cgf",0,"Trees"},
 {"marsh_tree_e_wet","objects/natural/vegetation/trees/normal_trees/marsh_trees/marsh_tree_e_wet.cgf",0,"Trees"},
 {"fagus_sylvatica_s","objects/natural/vegetation/trees/normal_trees/mistletoe/fagus_sylvatica_s.cgf",0,"Trees"},
 {"mistletoe_fagus_a","objects/natural/vegetation/trees/normal_trees/mistletoe/mistletoe_fagus_a.cgf",0,"Trees"},
 {"mistletoe_fagus_b","objects/natural/vegetation/trees/normal_trees/mistletoe/mistletoe_fagus_b.cgf",0,"Trees"},
 {"mistletoe_fagus_c","objects/natural/vegetation/trees/normal_trees/mistletoe/mistletoe_fagus_c.cgf",0,"Trees"},
 {"mistletoe_fagus_d","objects/natural/vegetation/trees/normal_trees/mistletoe/mistletoe_fagus_d.cgf",0,"Trees"},
 {"mistletoe_fagus_e","objects/natural/vegetation/trees/normal_trees/mistletoe/mistletoe_fagus_e.cgf",0,"Trees"},
 {"mistletoe_quercus_a","objects/natural/vegetation/trees/normal_trees/mistletoe/mistletoe_quercus_a.cgf",0,"Trees"},
 {"mistletoe_quercus_b","objects/natural/vegetation/trees/normal_trees/mistletoe/mistletoe_quercus_b.cgf",0,"Trees"},
 {"mistletoe_tilia_a","objects/natural/vegetation/trees/normal_trees/mistletoe/mistletoe_tilia_a.cgf",0,"Trees"},
 {"mistletoe_tilia_b","objects/natural/vegetation/trees/normal_trees/mistletoe/mistletoe_tilia_b.cgf",0,"Trees"},
 {"pinus_sylvestris_a","objects/natural/vegetation/trees/normal_trees/pinus_sylvestris/pinus_sylvestris_a.cgf",0,"Trees"},
 {"pinus_sylvestris_b","objects/natural/vegetation/trees/normal_trees/pinus_sylvestris/pinus_sylvestris_b.cgf",0,"Trees"},
 {"pinus_sylvestris_bark_piece","objects/natural/vegetation/trees/normal_trees/pinus_sylvestris/pinus_sylvestris_bark_piece.cgf",0,"Trees"},
 {"pinus_sylvestris_bark_piece_opened","objects/natural/vegetation/trees/normal_trees/pinus_sylvestris/pinus_sylvestris_bark_piece_opened.cgf",0,"Trees"},
 {"pinus_sylvestris_c","objects/natural/vegetation/trees/normal_trees/pinus_sylvestris/pinus_sylvestris_c.cgf",0,"Trees"},
 {"pinus_sylvestris_d","objects/natural/vegetation/trees/normal_trees/pinus_sylvestris/pinus_sylvestris_d.cgf",0,"Trees"},
 {"pinus_sylvestris_e","objects/natural/vegetation/trees/normal_trees/pinus_sylvestris/pinus_sylvestris_e.cgf",0,"Trees"},
 {"pinus_sylvestris_f","objects/natural/vegetation/trees/normal_trees/pinus_sylvestris/pinus_sylvestris_f.cgf",0,"Trees"},
 {"pinus_sylvestris_forest_a","objects/natural/vegetation/trees/normal_trees/pinus_sylvestris/pinus_sylvestris_forest_a.cgf",0,"Trees"},
 {"pinus_sylvestris_forest_b","objects/natural/vegetation/trees/normal_trees/pinus_sylvestris/pinus_sylvestris_forest_b.cgf",0,"Trees"},
 {"pinus_sylvestris_forest_b_stash","objects/natural/vegetation/trees/normal_trees/pinus_sylvestris/pinus_sylvestris_forest_b_stash.cgf",0,"Trees"},
 {"pinus_sylvestris_forest_c","objects/natural/vegetation/trees/normal_trees/pinus_sylvestris/pinus_sylvestris_forest_c.cgf",0,"Trees"},
 {"pinus_sylvestris_forest_d","objects/natural/vegetation/trees/normal_trees/pinus_sylvestris/pinus_sylvestris_forest_d.cgf",0,"Trees"},
 {"pinus_sylvestris_forest_e","objects/natural/vegetation/trees/normal_trees/pinus_sylvestris/pinus_sylvestris_forest_e.cgf",0,"Trees"},
 {"pinus_sylvestris_g","objects/natural/vegetation/trees/normal_trees/pinus_sylvestris/pinus_sylvestris_g.cgf",0,"Trees"},
 {"quercus_a","objects/natural/vegetation/trees/normal_trees/quercus_robur/quercus_a.cgf",0,"Trees"},
 {"quercus_a_v2","objects/natural/vegetation/trees/normal_trees/quercus_robur/quercus_a_v2.cgf",0,"Trees"},
 {"quercus_b","objects/natural/vegetation/trees/normal_trees/quercus_robur/quercus_b.cgf",0,"Trees"},
 {"quercus_c","objects/natural/vegetation/trees/normal_trees/quercus_robur/quercus_c.cgf",0,"Trees"},
 {"quercus_d","objects/natural/vegetation/trees/normal_trees/quercus_robur/quercus_d.cgf",0,"Trees"},
 {"quercus_dead_a","objects/natural/vegetation/trees/normal_trees/quercus_robur/quercus_dead_a.cgf",0,"Trees"},
 {"quercus_dead_b","objects/natural/vegetation/trees/normal_trees/quercus_robur/quercus_dead_b.cgf",0,"Trees"},
 {"quercus_dead_c","objects/natural/vegetation/trees/normal_trees/quercus_robur/quercus_dead_c.cgf",0,"Trees"},
 {"quercus_e","objects/natural/vegetation/trees/normal_trees/quercus_robur/quercus_e.cgf",0,"Trees"},
 {"quercus_e_deformed","objects/natural/vegetation/trees/normal_trees/quercus_robur/quercus_e_deformed.cgf",0,"Trees"},
 {"quercus_f","objects/natural/vegetation/trees/normal_trees/quercus_robur/quercus_f.cgf",0,"Trees"},
 {"quercus_g","objects/natural/vegetation/trees/normal_trees/quercus_robur/quercus_g.cgf",0,"Trees"},
 {"quercus_h","objects/natural/vegetation/trees/normal_trees/quercus_robur/quercus_h.cgf",0,"Trees"},
 {"quercus_i","objects/natural/vegetation/trees/normal_trees/quercus_robur/quercus_i.cgf",0,"Trees"},
 {"quercus_sparse_a","objects/natural/vegetation/trees/normal_trees/quercus_robur/quercus_sparse_a.cgf",0,"Trees"},
 {"quercus_sparse_b","objects/natural/vegetation/trees/normal_trees/quercus_robur/quercus_sparse_b.cgf",0,"Trees"},
 {"quercus_undergrowth_a","objects/natural/vegetation/trees/normal_trees/quercus_robur/quercus_undergrowth_a.cgf",0,"Trees"},
 {"quercus_undergrowth_b","objects/natural/vegetation/trees/normal_trees/quercus_robur/quercus_undergrowth_b.cgf",0,"Trees"},
 {"quercus_undergrowth_c","objects/natural/vegetation/trees/normal_trees/quercus_robur/quercus_undergrowth_c.cgf",0,"Trees"},
 {"quercus_undergrowth_d","objects/natural/vegetation/trees/normal_trees/quercus_robur/quercus_undergrowth_d.cgf",0,"Trees"},
 {"quercus_undergrowth_e","objects/natural/vegetation/trees/normal_trees/quercus_robur/quercus_undergrowth_e.cgf",0,"Trees"},
 {"quercus_undergrowth_f","objects/natural/vegetation/trees/normal_trees/quercus_robur/quercus_undergrowth_f.cgf",0,"Trees"},
 {"salix_small","objects/natural/vegetation/trees/normal_trees/salix/salix_small.cgf",0,"Trees"},
 {"salix_alba_a","objects/natural/vegetation/trees/normal_trees/salix_alba/salix_alba_a.cgf",0,"Trees"},
 {"salix_alba_b","objects/natural/vegetation/trees/normal_trees/salix_alba/salix_alba_b.cgf",0,"Trees"},
 {"salix_alba_c","objects/natural/vegetation/trees/normal_trees/salix_alba/salix_alba_c.cgf",0,"Trees"},
 {"salix_alba_d","objects/natural/vegetation/trees/normal_trees/salix_alba/salix_alba_d.cgf",0,"Trees"},
 {"salix_alba_e","objects/natural/vegetation/trees/normal_trees/salix_alba/salix_alba_e.cgf",0,"Trees"},
 {"salix_alba_f","objects/natural/vegetation/trees/normal_trees/salix_alba/salix_alba_f.cgf",0,"Trees"},
 {"salix_alba_g","objects/natural/vegetation/trees/normal_trees/salix_alba/salix_alba_g.cgf",0,"Trees"},
 {"salix_alba_h","objects/natural/vegetation/trees/normal_trees/salix_alba/salix_alba_h.cgf",0,"Trees"},
 {"sorbus_a","objects/natural/vegetation/trees/normal_trees/sorbus/sorbus_a.cgf",0,"Trees"},
 {"sorbus_b","objects/natural/vegetation/trees/normal_trees/sorbus/sorbus_b.cgf",0,"Trees"},
 {"sorbus_c","objects/natural/vegetation/trees/normal_trees/sorbus/sorbus_c.cgf",0,"Trees"},
 {"sorbus_d","objects/natural/vegetation/trees/normal_trees/sorbus/sorbus_d.cgf",0,"Trees"},
 {"tilia_cordata","objects/natural/vegetation/trees/normal_trees/tilia_cordata/tilia_cordata.cgf",0,"Trees"},
 {"tilia_cordata_a","objects/natural/vegetation/trees/normal_trees/tilia_cordata/tilia_cordata_a.cgf",0,"Trees"},
 {"tilia_cordata_b","objects/natural/vegetation/trees/normal_trees/tilia_cordata/tilia_cordata_b.cgf",0,"Trees"},
 {"tilia_cordata_c","objects/natural/vegetation/trees/normal_trees/tilia_cordata/tilia_cordata_c.cgf",0,"Trees"},
 {"tilia_cordata_d","objects/natural/vegetation/trees/normal_trees/tilia_cordata/tilia_cordata_d.cgf",0,"Trees"},
 {"tilia_cordata_e","objects/natural/vegetation/trees/normal_trees/tilia_cordata/tilia_cordata_e.cgf",0,"Trees"},
 {"tilia_cordata_f","objects/natural/vegetation/trees/normal_trees/tilia_cordata/tilia_cordata_f.cgf",0,"Trees"},
 {"tilia_cordata_skalice_tavern","objects/natural/vegetation/trees/normal_trees/tilia_cordata/tilia_cordata_skalice_tavern.cgf",0,"Trees"},
 {"tilia_cordata_skalice_tavern_trunk","objects/natural/vegetation/trees/normal_trees/tilia_cordata/tilia_cordata_skalice_tavern_trunk.cgf",0,"Trees"},
 {"rotten_tree_a","objects/natural/vegetation/trees/rotten_trees/rotten_tree_a.cgf",0,"Trees"},
 {"rotten_tree_b","objects/natural/vegetation/trees/rotten_trees/rotten_tree_b.cgf",0,"Trees"},
 {"rotten_tree_c","objects/natural/vegetation/trees/rotten_trees/rotten_tree_c.cgf",0,"Trees"},
 {"blackberry_bush_a","objects/natural/vegetation/bushes/berries/blackberry_bush_a.cgf",0,"Garden"},
 {"blackberry_bush_b","objects/natural/vegetation/bushes/berries/blackberry_bush_b.cgf",0,"Garden"},
 {"blackberry_bush_c","objects/natural/vegetation/bushes/berries/blackberry_bush_c.cgf",0,"Garden"},
 {"blackberry_bush_cluster_a","objects/natural/vegetation/bushes/berries/blackberry_bush_cluster_a.cgf",0,"Garden"},
 {"blackberry_bush_d","objects/natural/vegetation/bushes/berries/blackberry_bush_d.cgf",0,"Garden"},
 {"blueberry_bush_a","objects/natural/vegetation/bushes/berries/blueberry_bush_a.cgf",0,"Garden"},
 {"blueberry_bush_b","objects/natural/vegetation/bushes/berries/blueberry_bush_b.cgf",0,"Garden"},
 {"blueberry_bush_c","objects/natural/vegetation/bushes/berries/blueberry_bush_c.cgf",0,"Garden"},
 {"blueberry_bush_cluster_a","objects/natural/vegetation/bushes/berries/blueberry_bush_cluster_a.cgf",0,"Garden"},
 {"raspeberry_bush_a","objects/natural/vegetation/bushes/berries/raspeberry_bush_a.cgf",0,"Garden"},
 {"raspeberry_bush_b","objects/natural/vegetation/bushes/berries/raspeberry_bush_b.cgf",0,"Garden"},
 {"raspeberry_bush_c","objects/natural/vegetation/bushes/berries/raspeberry_bush_c.cgf",0,"Garden"},
 {"raspeberry_bush_cluster","objects/natural/vegetation/bushes/berries/raspeberry_bush_cluster.cgf",0,"Garden"},
 {"raspeberry_bush_d","objects/natural/vegetation/bushes/berries/raspeberry_bush_d.cgf",0,"Garden"},
 {"corylus_a","objects/natural/vegetation/bushes/corylus/corylus_a.cgf",0,"Garden"},
 {"corylus_b","objects/natural/vegetation/bushes/corylus/corylus_b.cgf",0,"Garden"},
 {"corylus_c","objects/natural/vegetation/bushes/corylus/corylus_c.cgf",0,"Garden"},
 {"corylus_d","objects/natural/vegetation/bushes/corylus/corylus_d.cgf",0,"Garden"},
 {"corylus_e","objects/natural/vegetation/bushes/corylus/corylus_e.cgf",0,"Garden"},
 {"corylus_small_a","objects/natural/vegetation/bushes/corylus/corylus_small_a.cgf",0,"Garden"},
 {"crataegus_a","objects/natural/vegetation/bushes/crataegus/crataegus_a.cgf",0,"Garden"},
 {"crataegus_b","objects/natural/vegetation/bushes/crataegus/crataegus_b.cgf",0,"Garden"},
 {"crataegus_c","objects/natural/vegetation/bushes/crataegus/crataegus_c.cgf",0,"Garden"},
 {"crataegus_d","objects/natural/vegetation/bushes/crataegus/crataegus_d.cgf",0,"Garden"},
 {"crataegus_e","objects/natural/vegetation/bushes/crataegus/crataegus_e.cgf",0,"Garden"},
 {"crataegus_small_a","objects/natural/vegetation/bushes/crataegus/crataegus_small_a.cgf",0,"Garden"},
 {"hops_garden_a","objects/natural/vegetation/bushes/hops_garden_a.cgf",0,"Garden"},
 {"hops_garden_b","objects/natural/vegetation/bushes/hops_garden_b.cgf",0,"Garden"},
 {"hops_garden_b_construction","objects/natural/vegetation/bushes/hops_garden_b_construction.cgf",0,"Garden"},
 {"hops_garden_c","objects/natural/vegetation/bushes/hops_garden_c.cgf",0,"Garden"},
 {"hops_garden_c_construction","objects/natural/vegetation/bushes/hops_garden_c_construction.cgf",0,"Garden"},
 {"hops_garden_d","objects/natural/vegetation/bushes/hops_garden_d.cgf",0,"Garden"},
 {"hops_garden_e","objects/natural/vegetation/bushes/hops_garden_e.cgf",0,"Garden"},
 {"hops_garden_f","objects/natural/vegetation/bushes/hops_garden_f.cgf",0,"Garden"},
 {"hops_garden_g","objects/natural/vegetation/bushes/hops_garden_g.cgf",0,"Garden"},
 {"prunus_spinosa_a","objects/natural/vegetation/bushes/prunus_spinosa/prunus_spinosa_a.cgf",0,"Garden"},
 {"prunus_spinosa_b","objects/natural/vegetation/bushes/prunus_spinosa/prunus_spinosa_b.cgf",0,"Garden"},
 {"prunus_spinosa_c","objects/natural/vegetation/bushes/prunus_spinosa/prunus_spinosa_c.cgf",0,"Garden"},
 {"prunus_spinosa_d","objects/natural/vegetation/bushes/prunus_spinosa/prunus_spinosa_d.cgf",0,"Garden"},
 {"prunus_spinosa_e","objects/natural/vegetation/bushes/prunus_spinosa/prunus_spinosa_e.cgf",0,"Garden"},
 {"prunus_spinosa_small_a","objects/natural/vegetation/bushes/prunus_spinosa/prunus_spinosa_small_a.cgf",0,"Garden"},
 {"rosa_a","objects/natural/vegetation/bushes/rosa/rosa_a.cgf",0,"Garden"},
 {"rosa_a_no_blossoms","objects/natural/vegetation/bushes/rosa/rosa_a_no_blossoms.cgf",0,"Garden"},
 {"rosa_a_white","objects/natural/vegetation/bushes/rosa/rosa_a_white.cgf",0,"Garden"},
 {"salix_cinerea_a","objects/natural/vegetation/bushes/salix_cinerea/salix_cinerea_a.cgf",0,"Garden"},
 {"salix_cinerea_b","objects/natural/vegetation/bushes/salix_cinerea/salix_cinerea_b.cgf",0,"Garden"},
 {"salix_cinerea_c","objects/natural/vegetation/bushes/salix_cinerea/salix_cinerea_c.cgf",0,"Garden"},
 {"salix_cinerea_d","objects/natural/vegetation/bushes/salix_cinerea/salix_cinerea_d.cgf",0,"Garden"},
 {"sambucus_nigra_a","objects/natural/vegetation/bushes/sambucus_nigra/sambucus_nigra_a.cgf",0,"Garden"},
 {"sambucus_nigra_a_flowers","objects/natural/vegetation/bushes/sambucus_nigra/sambucus_nigra_a_flowers.cgf",0,"Garden"},
 {"sambucus_nigra_b","objects/natural/vegetation/bushes/sambucus_nigra/sambucus_nigra_b.cgf",0,"Garden"},
 {"sambucus_nigra_b_flowers","objects/natural/vegetation/bushes/sambucus_nigra/sambucus_nigra_b_flowers.cgf",0,"Garden"},
 {"sambucus_nigra_c","objects/natural/vegetation/bushes/sambucus_nigra/sambucus_nigra_c.cgf",0,"Garden"},
 {"sambucus_nigra_d","objects/natural/vegetation/bushes/sambucus_nigra/sambucus_nigra_d.cgf",0,"Garden"},
 {"sambucus_nigra_dry","objects/natural/vegetation/bushes/sambucus_nigra/sambucus_nigra_dry.cgf",0,"Garden"},
 {"sambucus_nigra_e","objects/natural/vegetation/bushes/sambucus_nigra/sambucus_nigra_e.cgf",0,"Garden"},
 {"sambucus_nigra_small_a","objects/natural/vegetation/bushes/sambucus_nigra/sambucus_nigra_small_a.cgf",0,"Garden"},
 {"sambucus_nigra_small_b","objects/natural/vegetation/bushes/sambucus_nigra/sambucus_nigra_small_b.cgf",0,"Garden"},
 {"vitis_a","objects/natural/vegetation/bushes/vitis/vitis_a.cgf",0,"Garden"},
 {"vitis_b","objects/natural/vegetation/bushes/vitis/vitis_b.cgf",0,"Garden"},
 {"vitis_c","objects/natural/vegetation/bushes/vitis/vitis_c.cgf",0,"Garden"},
 {"vitis_for_fence_a","objects/natural/vegetation/bushes/vitis/vitis_for_fence_a.cgf",0,"Garden"},
 {"vitis_for_fence_mid","objects/natural/vegetation/bushes/vitis/vitis_for_fence_mid.cgf",0,"Garden"},
 {"vitis_house_a_branches","objects/natural/vegetation/bushes/vitis/vitis_house_a_branches.cgf",0,"Garden"},
 {"vitis_house_a_leaves_a","objects/natural/vegetation/bushes/vitis/vitis_house_a_leaves_a.cgf",0,"Garden"},
 {"vitis_house_a_leaves_b","objects/natural/vegetation/bushes/vitis/vitis_house_a_leaves_b.cgf",0,"Garden"},
 {"vitis_house_trunk_a","objects/natural/vegetation/bushes/vitis/vitis_house_trunk_a.cgf",0,"Garden"},
 {"vitis_house_trunk_a_leaves","objects/natural/vegetation/bushes/vitis/vitis_house_trunk_a_leaves.cgf",0,"Garden"},
 {"vitis_house_trunk_b","objects/natural/vegetation/bushes/vitis/vitis_house_trunk_b.cgf",0,"Garden"},
 {"vitis_house_trunk_c","objects/natural/vegetation/bushes/vitis/vitis_house_trunk_c.cgf",0,"Garden"},
 {"vitis_house_trunk_d_corner","objects/natural/vegetation/bushes/vitis/vitis_house_trunk_d_corner.cgf",0,"Garden"},
 {"vitis_house_trunk_d_leaves","objects/natural/vegetation/bushes/vitis/vitis_house_trunk_d_leaves.cgf",0,"Garden"},
 {"vitis_house_trunk_e_gate","objects/natural/vegetation/bushes/vitis/vitis_house_trunk_e_gate.cgf",0,"Garden"},
 {"vitis_house_trunk_e_leaves","objects/natural/vegetation/bushes/vitis/vitis_house_trunk_e_leaves.cgf",0,"Garden"},
 {"ajuga","objects/natural/vegetation/field/plants/ajuga.cgf",0,"Garden"},
 {"alchemilla","objects/natural/vegetation/field/plants/alchemilla.cgf",0,"Garden"},
 {"alliaria","objects/natural/vegetation/field/plants/alliaria.cgf",0,"Garden"},
 {"artemisia","objects/natural/vegetation/field/plants/artemisia.cgf",0,"Garden"},
 {"artemisia_b","objects/natural/vegetation/field/plants/artemisia_b.cgf",0,"Garden"},
 {"articum_lappa_mid_a","objects/natural/vegetation/field/plants/articum_lappa_mid_a.cgf",0,"Garden"},
 {"articum_lappa_mid_b","objects/natural/vegetation/field/plants/articum_lappa_mid_b.cgf",0,"Garden"},
 {"articum_lappa_small_a","objects/natural/vegetation/field/plants/articum_lappa_small_a.cgf",0,"Garden"},
 {"articum_lappa_small_b","objects/natural/vegetation/field/plants/articum_lappa_small_b.cgf",0,"Garden"},
 {"articum_lappa_tall_a","objects/natural/vegetation/field/plants/articum_lappa_tall_a.cgf",0,"Garden"},
 {"asarum","objects/natural/vegetation/field/plants/asarum.cgf",0,"Garden"},
 {"atriplex_hortensis","objects/natural/vegetation/field/plants/atriplex_hortensis.cgf",0,"Garden"},
 {"atropa_belladonna","objects/natural/vegetation/field/plants/atropa_belladonna.cgf",0,"Garden"},
 {"bistorta","objects/natural/vegetation/field/plants/bistorta.cgf",0,"Garden"},
 {"bromus","objects/natural/vegetation/field/plants/bromus.cgf",0,"Garden"},
 {"calendula_officinalis","objects/natural/vegetation/field/plants/calendula_officinalis.cgf",0,"Garden"},
 {"centaurea_cyanus","objects/natural/vegetation/field/plants/centaurea_cyanus.cgf",0,"Garden"},
 {"chaerophyllum","objects/natural/vegetation/field/plants/chaerophyllum.cgf",0,"Garden"},
 {"cichorium_intybus","objects/natural/vegetation/field/plants/cichorium_intybus.cgf",0,"Garden"},
 {"cirsium","objects/natural/vegetation/field/plants/cirsium.cgf",0,"Garden"},
 {"cnicus_benedictus","objects/natural/vegetation/field/plants/cnicus_benedictus.cgf",0,"Garden"},
 {"dispacus_fullonum","objects/natural/vegetation/field/plants/dispacus_fullonum.cgf",0,"Garden"},
 {"equisetum","objects/natural/vegetation/field/plants/equisetum.cgf",0,"Garden"},
 {"euphrasia_rostkoviana","objects/natural/vegetation/field/plants/euphrasia_rostkoviana.cgf",0,"Garden"},
 {"farmland_straw","objects/natural/vegetation/field/plants/farmland_straw.cgf",0,"Garden"},
 {"filipendula_ulmaria_a","objects/natural/vegetation/field/plants/filipendula_ulmaria_a.cgf",0,"Garden"},
 {"galium_a","objects/natural/vegetation/field/plants/galium_a.cgf",0,"Garden"},
 {"hypericum_perforatum","objects/natural/vegetation/field/plants/hypericum_perforatum.cgf",0,"Garden"},
 {"lamiaceae","objects/natural/vegetation/field/plants/lamiaceae.cgf",0,"Garden"},
 {"lithospermum_01","objects/natural/vegetation/field/plants/lithospermum_01.cgf",0,"Garden"},
 {"lithospermum_a","objects/natural/vegetation/field/plants/lithospermum_a.cgf",0,"Garden"},
 {"lychnis","objects/natural/vegetation/field/plants/lychnis.cgf",0,"Garden"},
 {"maianthemum_bifolium","objects/natural/vegetation/field/plants/maianthemum_bifolium.cgf",0,"Garden"},
 {"matricaria_chamomilla","objects/natural/vegetation/field/plants/matricaria_chamomilla.cgf",0,"Garden"},
 {"mentha","objects/natural/vegetation/field/plants/mentha.cgf",0,"Garden"},
 {"myosotis","objects/natural/vegetation/field/plants/myosotis.cgf",0,"Garden"},
 {"papaver_rhoeas_a","objects/natural/vegetation/field/plants/papaver_rhoeas_a.cgf",0,"Garden"},
 {"papaver_rhoeas_b","objects/natural/vegetation/field/plants/papaver_rhoeas_b.cgf",0,"Garden"},
 {"papaver_somniferum_a","objects/natural/vegetation/field/plants/papaver_somniferum_a.cgf",0,"Garden"},
 {"paris_quadrifolia","objects/natural/vegetation/field/plants/paris_quadrifolia.cgf",0,"Garden"},
 {"phleum_pratense","objects/natural/vegetation/field/plants/phleum_pratense.cgf",0,"Garden"},
 {"plantago_a","objects/natural/vegetation/field/plants/plantago_a.cgf",0,"Garden"},
 {"polygonatum","objects/natural/vegetation/field/plants/polygonatum.cgf",0,"Garden"},
 {"primula","objects/natural/vegetation/field/plants/primula.cgf",0,"Garden"},
 {"pulmonaria","objects/natural/vegetation/field/plants/pulmonaria.cgf",0,"Garden"},
 {"ranunculus","objects/natural/vegetation/field/plants/ranunculus.cgf",0,"Garden"},
 {"rosmarinus","objects/natural/vegetation/field/plants/rosmarinus.cgf",0,"Garden"},
 {"rumex_acetosa","objects/natural/vegetation/field/plants/rumex_acetosa.cgf",0,"Garden"},
 {"ruta_graveolens","objects/natural/vegetation/field/plants/ruta_graveolens.cgf",0,"Garden"},
 {"salvia_officinalis","objects/natural/vegetation/field/plants/salvia_officinalis.cgf",0,"Garden"},
 {"sanguisorba_officinalis","objects/natural/vegetation/field/plants/sanguisorba_officinalis.cgf",0,"Garden"},
 {"stellaria","objects/natural/vegetation/field/plants/stellaria.cgf",0,"Garden"},
 {"swamp_underwater_plant_a","objects/natural/vegetation/field/plants/swamp_underwater_plant_a.cgf",0,"Garden"},
 {"swamp_underwater_plant_b","objects/natural/vegetation/field/plants/swamp_underwater_plant_b.cgf",0,"Garden"},
 {"symphytum_officinale","objects/natural/vegetation/field/plants/symphytum_officinale.cgf",0,"Garden"},
 {"tanacetum_parthenium","objects/natural/vegetation/field/plants/tanacetum_parthenium.cgf",0,"Garden"},
 {"taraxacum_officinale","objects/natural/vegetation/field/plants/taraxacum_officinale.cgf",0,"Garden"},
 {"thlaspi_arvense","objects/natural/vegetation/field/plants/thlaspi_arvense.cgf",0,"Garden"},
 {"urtica_dioica","objects/natural/vegetation/field/plants/urtica_dioica.cgf",0,"Garden"},
 {"urtica_dioica_tall","objects/natural/vegetation/field/plants/urtica_dioica_tall.cgf",0,"Garden"},
 {"veronica_a","objects/natural/vegetation/field/plants/veronica_a.cgf",0,"Garden"},
 {"vincetoxicum","objects/natural/vegetation/field/plants/vincetoxicum.cgf",0,"Garden"},
 {"bear_garlic_static","objects/natural/vegetation/plants/bear_garlic_static.cgf",0,"Garden"},
 {"bear_garlic_veg","objects/natural/vegetation/plants/bear_garlic_veg.cgf",0,"Garden"},
 {"beet_static","objects/natural/vegetation/plants/beet_static.cgf",0,"Garden"},
 {"beet_static_no_green","objects/natural/vegetation/plants/beet_static_no_green.cgf",0,"Garden"},
 {"beet_veg","objects/natural/vegetation/plants/beet_veg.cgf",0,"Garden"},
 {"calluna_vulgaris_a","objects/natural/vegetation/plants/calluna_vulgaris_a.cgf",0,"Garden"},
 {"calluna_vulgaris_b","objects/natural/vegetation/plants/calluna_vulgaris_b.cgf",0,"Garden"},
 {"calluna_vulgaris_c","objects/natural/vegetation/plants/calluna_vulgaris_c.cgf",0,"Garden"},
 {"cucumber_veg_a","objects/natural/vegetation/plants/cucumber_veg_a.cgf",0,"Garden"},
 {"cucumber_veg_b","objects/natural/vegetation/plants/cucumber_veg_b.cgf",0,"Garden"},
 {"horseradish_static","objects/natural/vegetation/plants/horseradish_static.cgf",0,"Garden"},
 {"horseradish_veg","objects/natural/vegetation/plants/horseradish_veg.cgf",0,"Garden"},
 {"lepidium","objects/natural/vegetation/plants/lepidium.cgf",0,"Garden"},
 {"mustard_merged","objects/natural/vegetation/plants/mustard_merged.cgf",0,"Garden"},
 {"mustard_static","objects/natural/vegetation/plants/mustard_static.cgf",0,"Garden"},
 {"mustard_veg","objects/natural/vegetation/plants/mustard_veg.cgf",0,"Garden"},
 {"mustard_veg_a","objects/natural/vegetation/plants/mustard_veg_a.cgf",0,"Garden"},
 {"mustard_veg_b","objects/natural/vegetation/plants/mustard_veg_b.cgf",0,"Garden"},
 {"onion_wild","objects/natural/vegetation/plants/onion_wild.cgf",0,"Garden"},
 {"orach","objects/natural/vegetation/plants/orach.cgf",0,"Garden"},
 {"pea_plant_a","objects/natural/vegetation/plants/pea_plant_a.cgf",0,"Garden"},
 {"pea_plant_b","objects/natural/vegetation/plants/pea_plant_b.cgf",0,"Garden"},
 {"pea_plant_c","objects/natural/vegetation/plants/pea_plant_c.cgf",0,"Garden"},
 {"purslane","objects/natural/vegetation/plants/purslane.cgf",0,"Garden"},
 {"rapeseed_a","objects/natural/vegetation/plants/rapeseed_a.cgf",0,"Garden"},
 {"rapeseed_b","objects/natural/vegetation/plants/rapeseed_b.cgf",0,"Garden"},
 {"skirret","objects/natural/vegetation/plants/skirret.cgf",0,"Garden"},
 {"sorrel","objects/natural/vegetation/plants/sorrel.cgf",0,"Garden"},
 {"bridge_a","objects/manmade/structures/logistical/bridges/bridge_a.cgf",0,"Paths"},
 {"bridge_b","objects/manmade/structures/logistical/bridges/bridge_b.cgf",0,"Paths"},
 {"bridge_simple_a","objects/manmade/structures/logistical/bridges/bridge_simple_a.cgf",0,"Paths"},
 {"common_bridge_base","objects/manmade/structures/logistical/bridges/common_bridge_base.cgf",0,"Paths"},
 {"common_bridge_covered_connection","objects/manmade/structures/logistical/bridges/common_bridge_covered_connection.cgf",0,"Paths"},
 {"common_bridge_covered_railing","objects/manmade/structures/logistical/bridges/common_bridge_covered_railing.cgf",0,"Paths"},
 {"common_bridge_covered_railing_side_a","objects/manmade/structures/logistical/bridges/common_bridge_covered_railing_side_a.cgf",0,"Paths"},
 {"common_bridge_covered_railing_side_b","objects/manmade/structures/logistical/bridges/common_bridge_covered_railing_side_b.cgf",0,"Paths"},
 {"common_bridge_covered_roof","objects/manmade/structures/logistical/bridges/common_bridge_covered_roof.cgf",0,"Paths"},
 {"common_bridge_deck","objects/manmade/structures/logistical/bridges/common_bridge_deck.cgf",0,"Paths"},
 {"common_bridge_deck_half","objects/manmade/structures/logistical/bridges/common_bridge_deck_half.cgf",0,"Paths"},
 {"common_bridge_frame","objects/manmade/structures/logistical/bridges/common_bridge_frame.cgf",0,"Paths"},
 {"common_bridge_railing","objects/manmade/structures/logistical/bridges/common_bridge_railing.cgf",0,"Paths"},
 {"common_bridge_railing_beam","objects/manmade/structures/logistical/bridges/common_bridge_railing_beam.cgf",0,"Paths"},
 {"common_bridge_railing_side_a","objects/manmade/structures/logistical/bridges/common_bridge_railing_side_a.cgf",0,"Paths"},
 {"common_bridge_railing_side_b","objects/manmade/structures/logistical/bridges/common_bridge_railing_side_b.cgf",0,"Paths"},
 {"common_bridge_support","objects/manmade/structures/logistical/bridges/common_bridge_support.cgf",0,"Paths"},
 {"common_bridge_support_b","objects/manmade/structures/logistical/bridges/common_bridge_support_b.cgf",0,"Paths"},
 {"common_bridge_support_c","objects/manmade/structures/logistical/bridges/common_bridge_support_c.cgf",0,"Paths"},
 {"common_bridge_support_cross","objects/manmade/structures/logistical/bridges/common_bridge_support_cross.cgf",0,"Paths"},
 {"log_bridge_wide","objects/manmade/structures/logistical/bridges/log_bridge_wide.cgf",0,"Paths"},
 {"soil_path_a","objects/manmade/structures/logistical/paths/soil_path_a.cgf",0,"Paths"},
 {"soil_path_a_curve","objects/manmade/structures/logistical/paths/soil_path_a_curve.cgf",0,"Paths"},
 {"soil_path_b","objects/manmade/structures/logistical/paths/soil_path_b.cgf",0,"Paths"},
 {"soil_path_b_curve","objects/manmade/structures/logistical/paths/soil_path_b_curve.cgf",0,"Paths"},
 {"soil_path_c","objects/manmade/structures/logistical/paths/soil_path_c.cgf",0,"Paths"},
 {"soil_path_c_curve","objects/manmade/structures/logistical/paths/soil_path_c_curve.cgf",0,"Paths"},
 {"soil_path_d","objects/manmade/structures/logistical/paths/soil_path_d.cgf",0,"Paths"},
 {"soil_path_d_curve","objects/manmade/structures/logistical/paths/soil_path_d_curve.cgf",0,"Paths"},
 {"soil_path_e","objects/manmade/structures/logistical/paths/soil_path_e.cgf",0,"Paths"},
 {"soil_path_e_curve","objects/manmade/structures/logistical/paths/soil_path_e_curve.cgf",0,"Paths"},
 {"soil_path_f","objects/manmade/structures/logistical/paths/soil_path_f.cgf",0,"Paths"},
 {"soil_path_g","objects/manmade/structures/logistical/paths/soil_path_g.cgf",0,"Paths"},
 {"stair_single_ground_shabby_a","objects/manmade/structures/logistical/stairs/stair_single_ground_shabby_a.cgf",0,"Paths"},
 {"stair_single_ground_shabby_b","objects/manmade/structures/logistical/stairs/stair_single_ground_shabby_b.cgf",0,"Paths"},
 {"stair_single_wood_shabby_a","objects/manmade/structures/logistical/stairs/stair_single_wood_shabby_a.cgf",0,"Paths"},
 {"stair_single_wood_shabby_b","objects/manmade/structures/logistical/stairs/stair_single_wood_shabby_b.cgf",0,"Paths"},
 {"stairs_rotten","objects/manmade/structures/logistical/stairs/stairs_rotten.cgf",0,"Paths"},
 {"stairs_sandstone_a_140","objects/manmade/structures/logistical/stairs/stairs_sandstone_a_140.cgf",0,"Paths"},
 {"stairs_sandstone_a_short","objects/manmade/structures/logistical/stairs/stairs_sandstone_a_short.cgf",0,"Paths"},
 {"stairs_on_the_rock","objects/manmade/structures/logistical/stairs/unique/trosky/stairs_on_the_rock.cgf",0,"Paths"},
 {"terrace_a","objects/manmade/structures/logistical/terraces/terrace_a.cgf",0,"Paths"},
}
for _,c in ipairs(extra) do A.catalog[#A.catalog+1]=c end

A.categories[#A.categories+1]="Prefab TEST"
A.catalog[#A.catalog+1]={"bed_bench [Prefab]","Objects/manmade/common_furniture/benches/low/bench_shabby_d.cgf",0,"Prefab TEST","9dda50a3-39af-4273-8c3a-9c432236c36b"}
A.catalog[#A.catalog+1]={"bed_high [Prefab]","Objects/manmade/common_furniture/beds/high/bed_fancy_a.cgf",0,"Prefab TEST","299b6dc8-a361-4291-9c4e-19f3d458fa3f"}
A.catalog[#A.catalog+1]={"bed_high_double [Prefab]","Objects/manmade/common_furniture/beds/high/bed_double_fancy_a.cgf",0,"Prefab TEST","0e6646e7-6e49-48d6-b17c-7b76b45143c5"}
A.catalog[#A.catalog+1]={"bed_low [Prefab]","objects/manmade/common_furniture/beds/low/bed_shabby_a.cgf",0,"Prefab TEST","fe4b620f-dbae-4d21-b617-eff2f4a3c6ca"}
A.catalog[#A.catalog+1]={"bed_low_injured [Prefab]","objects/manmade/common_furniture/beds/low/bed_shabby_b.cgf",0,"Prefab TEST","e7d637ef-ede4-4bd7-9375-4045cf899483"}
A.catalog[#A.catalog+1]={"bed_low_ver1 [Prefab]","objects/manmade/common_furniture/beds/low/bed_shabby_a.cgf",0,"Prefab TEST","1e2d0350-535d-482d-8cda-4dbed1f61c2f"}
A.catalog[#A.catalog+1]={"bed_low_ver2 [Prefab]","objects/manmade/common_furniture/beds/low/bed_shabby_a.cgf",0,"Prefab TEST","33f85092-21c2-4bf1-9abd-676cc73f76a7"}
A.catalog[#A.catalog+1]={"bench_1place_low [Prefab]","Objects/manmade/common_furniture/benches/low/bench_shabby_c.cgf",0,"Prefab TEST","e51af3d2-c929-43e9-bfc9-37dc441706ab"}
A.catalog[#A.catalog+1]={"bench_1place_low_table [Prefab]","Objects/manmade/common_furniture/benches/low/bench_shabby_c.cgf",0,"Prefab TEST","c0a647ee-916c-45e4-b74a-0bc52b1e1bee"}
A.catalog[#A.catalog+1]={"bench_2places_high [Prefab]","objects/manmade/common_furniture/benches/high/bench_fancy_d_scrolls.cgf",0,"Prefab TEST","0ef7885e-e4eb-477c-87e8-b5497a55d785"}
A.catalog[#A.catalog+1]={"bench_2places_low [Prefab]","Objects/manmade/common_furniture/benches/low/bench_shabby_d.cgf",0,"Prefab TEST","f6a5d971-3544-415b-a75a-33bd9dcac9e4"}
A.catalog[#A.catalog+1]={"bench_2places_low_table [Prefab]","Objects/manmade/common_furniture/benches/low/bench_shabby_a.cgf",0,"Prefab TEST","63fecbc1-bd71-4c13-bee4-c0fc52943f6f"}
A.catalog[#A.catalog+1]={"bench_3places_low [Prefab]","Objects/manmade/common_furniture/benches/low/bench_rustic_210_a.cgf",0,"Prefab TEST","3f55e78c-0269-4345-ab90-3400d7d7c32a"}
A.catalog[#A.catalog+1]={"house_1s_2r_a [Prefab]","objects/manmade/structures/living/houses/house_1s_2r_a.cgf",0,"Prefab TEST","b9fc5597-0bde-41b8-b292-0198835aca7b"}
A.catalog[#A.catalog+1]={"house_1s_2r_a_base_cellar [Prefab]","objects/manmade/structures/living/houses/house_1s_2r_a_base_cellar.cgf",0,"Prefab TEST","8db16309-35fe-4491-8a44-83f409a6108f"}
A.catalog[#A.catalog+1]={"house_1s_2r_a_base_cellar_b [Prefab]","objects/manmade/structures/living/houses/house_1s_2r_a_base_cellar_b.cgf",0,"Prefab TEST","168bb721-3f41-46fe-a843-20700542f00b"}
A.catalog[#A.catalog+1]={"house_1s_2r_a_ruined_underground [Prefab]","objects/manmade/structures/living/houses/house_1s_2r_a_ruined_underground.cgf",0,"Prefab TEST","a056bada-d2e3-4411-bb6a-13e645e4ecf1"}
A.catalog[#A.catalog+1]={"house_1s_2r_b [Prefab]","objects/manmade/structures/living/houses/house_1s_2r_b.cgf",0,"Prefab TEST","9c7e487e-e025-4330-bd59-01ae7f9650cc"}
A.catalog[#A.catalog+1]={"house_1s_2r_b_base_cellar [Prefab]","objects/manmade/structures/living/houses/house_1s_2r_b_base_cellar.cgf",0,"Prefab TEST","0362bc06-954f-42d2-96a1-1dc7a351e7e2"}
A.catalog[#A.catalog+1]={"house_1s_3r_b [Prefab]","objects/manmade/structures/living/houses/house_1s_3r_b.cgf",0,"Prefab TEST","a7e6ac4a-b45e-4a01-a4f8-15b7b6bde2ea"}
A.catalog[#A.catalog+1]={"house_1s_3r_c [Prefab]","objects/manmade/structures/living/houses/house_1s_3r_c.cgf",0,"Prefab TEST","2e7d882c-eb6a-42b6-b1bf-50048da0cb7c"}
A.catalog[#A.catalog+1]={"house_1s_3r_c_mirrored [Prefab]","objects/manmade/structures/living/houses/house_1s_3r_c_mirrored.cgf",0,"Prefab TEST","aadd7757-8660-4b3a-a1e1-2cc409e8c32a"}
A.catalog[#A.catalog+1]={"house_1s_3r_d [Prefab]","objects/manmade/structures/living/houses/house_1s_3r_d.cgf",0,"Prefab TEST","edeeee3c-3652-4393-a90a-803a267140e4"}
A.catalog[#A.catalog+1]={"house_1s_3r_e [Prefab]","objects/manmade/structures/living/houses/house_1s_3r_e.cgf",0,"Prefab TEST","b11eeb2b-054d-43c4-b051-247073c54d05"}
A.catalog[#A.catalog+1]={"house_1s_3r_f [Prefab]","objects/manmade/structures/living/houses/house_1s_3r_f.cgf",0,"Prefab TEST","751920bd-8255-48db-bc45-e68691fd429a"}
A.catalog[#A.catalog+1]={"house_1s_3r_f_mirrored [Prefab]","objects/manmade/structures/living/houses/house_1s_3r_f_mirrored.cgf",0,"Prefab TEST","a730bf24-dfe1-4461-9d75-de286966957e"}
A.catalog[#A.catalog+1]={"house_1s_3r_g [Prefab]","objects/manmade/structures/living/houses/house_1s_3r_g.cgf",0,"Prefab TEST","59811682-fe4e-4213-a60f-133797112f9b"}
A.catalog[#A.catalog+1]={"house_1s_3r_h [Prefab]","objects/manmade/structures/living/houses/house_1s_3r_h.cgf",0,"Prefab TEST","026e8107-b7ab-40c9-a9f9-d2ae8c6af02b"}
A.catalog[#A.catalog+1]={"house_1s_3r_h_ruined [Prefab]","objects/manmade/structures/living/houses/house_1s_3r_h_ruined.cgf",0,"Prefab TEST","1c5d84b2-96d3-4474-9418-b8bbda771c60"}
A.catalog[#A.catalog+1]={"house_1s_4r_a [Prefab]","objects/manmade/structures/living/houses/house_1s_4r_a.cgf",0,"Prefab TEST","b426dfc3-14f3-4cfc-81e6-39f996185cb7"}
A.catalog[#A.catalog+1]={"house_1s_4r_angled_a [Prefab]","objects/manmade/structures/living/houses/house_1s_4r_angled_a.cgf",0,"Prefab TEST","ddff9876-2c33-48ab-9374-6a9311257dd3"}
A.catalog[#A.catalog+1]={"house_1s_4r_angled_a_mirrored [Prefab]","objects/manmade/structures/living/houses/house_1s_4r_angled_a_mirrored.cgf",0,"Prefab TEST","1de44479-ce4e-47d2-abc9-ea6cac2df05a"}
A.catalog[#A.catalog+1]={"house_1s_4r_angled_a_mirrored_short [Prefab]","objects/manmade/structures/living/houses/house_1s_4r_angled_a_mirrored_short.cgf",0,"Prefab TEST","3995aea6-e92b-4150-ade0-70c9410d4b04"}
A.catalog[#A.catalog+1]={"house_1s_4r_angled_c [Prefab]","objects/manmade/structures/living/houses/house_1s_4r_angled_c.cgf",0,"Prefab TEST","12f71f81-351e-49c6-958c-27e6bcbbb68d"}
A.catalog[#A.catalog+1]={"house_1s_4r_angled_c_mirrored [Prefab]","objects/manmade/structures/living/houses/house_1s_4r_angled_c_mirrored.cgf",0,"Prefab TEST","eca86cd1-eae5-4fb5-be63-d820dd87891e"}
A.catalog[#A.catalog+1]={"house_1s_4r_a_mirror [Prefab]","objects/manmade/structures/living/houses/house_1s_4r_a_mirror.cgf",0,"Prefab TEST","5842d1b8-ace6-4e89-ad79-0995b4780c1d"}
A.catalog[#A.catalog+1]={"house_1s_4r_b [Prefab]","objects/manmade/structures/living/houses/house_1s_4r_b.cgf",0,"Prefab TEST","e21f9e15-69b8-49dd-92ad-38f31c4ed8d8"}
A.catalog[#A.catalog+1]={"house_1s_4r_b_mirrored [Prefab]","objects/manmade/structures/living/houses/house_1s_4r_b_mirrored.cgf",0,"Prefab TEST","b85c91ed-df90-40db-bce1-1bb70e646f05"}
A.catalog[#A.catalog+1]={"house_1s_4r_c [Prefab]","objects/manmade/structures/living/houses/house_1s_4r_c.cgf",0,"Prefab TEST","d22c53fa-b298-4979-b54b-6404a9689071"}
A.catalog[#A.catalog+1]={"house_1s_4r_d [Prefab]","objects/manmade/structures/living/houses/house_1s_4r_d.cgf",0,"Prefab TEST","1fa7edb6-784e-4e30-84b1-414219801cf2"}
A.catalog[#A.catalog+1]={"house_1s_4r_d_mirrored [Prefab]","objects/manmade/structures/living/houses/house_1s_4r_d_mirrored.cgf",0,"Prefab TEST","8e9d48f8-b56b-48c5-aeee-2ad3691b1003"}
A.catalog[#A.catalog+1]={"house_1s_6r_a [Prefab]","objects/manmade/structures/living/houses/house_1s_6r_a.cgf",0,"Prefab TEST","4bb5ee91-ade6-4a96-85ca-9c380a01d82c"}
A.catalog[#A.catalog+1]={"house_1s_6r_b [Prefab]","objects/manmade/structures/living/houses/house_1s_6r_b.cgf",0,"Prefab TEST","e7a6fe89-fc5d-416f-b8eb-4f2f1996fb1d"}

A.cat=1; A.offset=0; A.yaw=0; A.line=false; A.spacing=2; A.limit=1000
local function add(label,model,kind)
 A.catalog[#A.catalog+1]={label,model,0,"Homestead",nil,kind}
end
local function model(name)
 for _,c in ipairs(A.catalog) do if c[1]==name then return c[2] end end
 error(name)
end
A.categories[#A.categories+1]='Homestead'
A.index=#A.catalog+1
A.cat=#A.categories
add("Cabin / bed + table",A.catalog[5][2],"home")
add("Cabin / empty",A.catalog[5][2],"empty")
add("Bed / sleep",A.catalog[8][2],"bed")
add("Well / solid core",model("well_wooden"),"well")
add("Fence / 2m barrier",model("fence_4rod_01"),"fence")
add("Deck / floor","objects/manmade/structures/logistical/bridges/common_bridge_deck_half.cgf","deck")
local desk=model("table_rustic_a_small")
local function hut(c) return c[6]=='home' or c[6]=='empty' end
function A:remove(r)
 if r.id then
  if self.catalog[r.i][5] then pcall(function() Game.DeletePrefab(r.id) end) end
  pcall(System.RemoveEntity,r.id)
 end
 for j=#(r.ids or {}),1,-1 do pcall(System.RemoveEntity,r.ids[j]) end
 r.ids=nil; r.id=nil
end
function A:assemble(r,c)
 local m=mercenaries
 local ids={}
 r.ids=ids; r.hidden={}
 local name='ArchitectKit_'..self.serial..'_'..math.random(10000,99999)..'_'
 local base={x=r.x,y=r.y,z=r.z}
 local walls,bed,trigger,parts=0,false,false,0
 -- Only the instance owns camp fields. No camp chest, camp save watcher or global sweep.
 local ctx=setmetatable({CampEntities=ids},{__index=m})
 function ctx:CampSnapToGround(p) return p end
 function ctx:SpawnHousePart(path,pos,x,y,z,scale)
  local e=assert(m.SpawnHousePart(self,path,pos,x,y,z,scale,name..(#ids+1)..'_',ids),'missing '..path)
  if path==m.CampHouseWallCollider then walls=walls+1; r.hidden[#r.hidden+1]=e.id else parts=parts+1 end
  return e
 end
 function ctx:SpawnCampBedTrigger(e,p,a)
  bed=true
  local t=System.SpawnEntity({class='BedTrigger',name=name..'sleep',position=self:CampRelativeOffset(p,a,self.CampPlayerBedTriggerOffset),
   scale=self.CampPlayerBedTriggerScale,properties={InteractorPriorityOverride=1,bSaved_by_game=false,bSerialize=false,
   Click={bIsActive=true,bedEntity=e,UseMessage='@ui_hud_sleep_and_save',bAllowNoOwner=0,bCheckOwner=0,esActionType='Stance',sAction='lying'}}})
  if t and t.id then
   ids[#ids+1]=t.id
   t:CreateLink('',e.id); e:CreateLink('mTrigger',t.id); trigger=true
  end
 end
 local ok,err=pcall(function()
  if hut(c) then
   if c[6]=='empty' then ctx.SpawnCampHouseBed=function() end end
   ctx:SpawnCampHouse(base,r.a-m.CampHouseFacingFix,name,ids)
   local expected=0
   for _,w in ipairs(m.CampHouseWalls) do
    local len=math.sqrt((w.bx-w.ax)^2+(w.by-w.ay)^2)
    expected=expected+(1+math.max(1,math.floor(len/math.max(.3,m.CampHouseWallStep*(w.sx or 1))+.5)))*#m.CampHouseWallLayerZ
   end
   assert(ctx.CampHouseCenter and walls==expected and walls>0 and parts==1+#m.CampHouseParts,'incomplete cabin')
   if c[6]=='home' then
    assert(bed,'bed missing')
    ctx:SpawnHousePart(desk,ctx:HouseLocalToWorld(base,r.a,2.9,-.74,.4),0,0,r.a)
   end
  elseif c[6]=='wall' or c[6]=='short' then
   local half=c[6]=='wall' and 1 or .5
   ctx:TileHouseWall(base,r.a,{ax=-half,ay=0,bx=half,by=0,sx=1,sy=.55,sz=1},false,name,ids)
   assert(walls>0,'empty wall')
  elseif c[6]=='bed' then
   ctx.CampHouseZ=0; ctx.CampHouseBedOffset={x=0,y=0,z=0,yaw=0}
   ctx:SpawnCampHouseBed(base,r.a,name,ids); assert(bed,'bed missing')
  else
   ctx:SpawnHousePart(c[2],base,0,0,r.a)
   if c[6]=='well' or c[6]=='fence' then
    for j=-2,2 do
     for k=1,2 do
      local p=ctx:HouseLocalToWorld(base,r.a,j*(c[6]=='well' and .2 or .4),0,k*.5-.25)
      assert(ctx:SpawnHouseWallCrate(p,r.a,1,c[6]=='well' and 1.6 or .45,.75,false,name,ids))
     end
    end
   end
  end
 end)
 if not ok then self:remove(r); self:msg('Kit failed: '..tostring(err)); return false end
 self:msg(string.format('Kit %d | parts %d | colliders %d | sleep link %s',r.i,#ids,walls,tostring(trigger)))
 return true
end
add("Invisible wall / 2m",model("fence_4rod_01"),"wall")
add("Invisible wall / 1m",model("fence_4rod_01"),"short")
function A:msg(s)
 System.LogAlways('[Architect] '..s)
 self.note=s; self.life=2.8
end
function A:level()
 local m=mercenaries
 if m and m.PatrolLocationRouteSet then
  local ok,set=pcall(function() return m:PatrolLocationRouteSet() end)
  if ok and set then
   if set.key=='PatrolRoutesTrosky' then return 'trosecko' end
   if set.key=='PatrolRoutesKuttenberg' then return 'kutnohorsko' end
  end
 end
end
function A:spawn(r)
 local c=self.catalog[r.i]; if not c then return false end
 self.serial=self.serial+1
 if c[6] then return self:assemble(r,c) end
 if c[5] then
  local e
  local ok,err=pcall(function()
   e=System.SpawnEntity({class='RuntimePrefab',name='ArchitectPrefab_'..self.serial..'_'..math.random(100000,999999),position={x=r.x,y=r.y,z=r.z},orientation={x=math.cos(r.a),y=math.sin(r.a),z=0},properties={guidPrefabTemplate=c[5],nMaxSpawn=0}})
   assert(e and e.id,'RuntimePrefab spawn failed')
   e:SetAngles({x=0,y=0,z=r.a})
   Game.MovePrefab(e.id)
   assert(e.Reset,"RuntimePrefab Reset missing")
   e:Reset()
  end)
  if not ok then if e and e.id then pcall(function() System.RemoveEntity(e.id) end) end; self:msg('Prefab ERROR '..tostring(err)); return false end
  r.id=e.id; self:msg('Prefab host created: '..c[1]); return true
 end
 local ok,e=pcall(function() return System.SpawnEntity({class='mercenaries_Prop',name='ArchitectProp_'..self.serial..'_'..math.random(100000,999999),position={x=r.x,y=r.y,z=r.z},orientation={x=math.cos(r.a),y=math.sin(r.a),z=0},properties={object_Model=c[2],bMissionCritical=false,bSaved_by_game=false,bSerialize=false,Physics={bPhysicalize=true,bRigidBody=false,bPushableByPlayers=false,Mass=-1,Density=-1}}}) end)
 if not ok or not e then return false end
 r.id=e.id; pcall(function() e:SetAngles({x=0,y=0,z=r.a}) end); return true
end
function A:save()
 local t={}; for _,r in ipairs(self.records) do if not self.catalog[r.i][5] then t[#t+1]=string.format('%d,%.5f,%.5f,%.5f,%.6f',r.i,r.x,r.y,r.z,r.a) end end
 local data=#t>0 and table.concat(t,';') or '-'
 local ok,err=pcall(function()
  assert(not mercenaries.UninstallScrubbed,'store disabled')
  mercenaries:SaveString(self.tag,data)
  assert(mercenaries:LoadString(self.tag)==data,'readback failed')
 end)
 if not ok then self:msg('SAVE ERROR '..tostring(err)) end
 return ok
end
function A:unlock()
 if self.mapLocked then
  pcall(function() ActionMapManager.EnableActionMap('player',true) end)
  self.mapLocked=false; self:msg('Player map restored')
 end
end
function A:lock()
 if not self:isBuilding() or self.fly then return end
 local ok,err=pcall(function() ActionMapManager.EnableActionMap('player',false) end)
 if ok then self.mapLocked=true; self:msg('Player map disabled TEST; B or arch_unlock restores; arch_confirm places') else self:msg(tostring(err)) end
end
function A:restore()
 if self.ready then return end
 if not player or not mercenaries or not mercenaries.LoadString then self:msg('Mercenaries not ready'); return end
 local level=self:level(); if not level then self:msg('Map unknown; refusing to build'); return end
 self.tag='ArchitectAlpha_'..level; self:msg('Map detected: '..level)
 local ok,s=pcall(function() return mercenaries:LoadString(self.tag) end)
 if not ok then self:msg('Load error'); return end
 if s and s~='-' and s~='' then
  local count=0
  for token in tostring(s):gmatch('[^;]+') do
   local id,x,y,z,a=token:match('^(%d+),([%d%.%-]+),([%d%.%-]+),([%d%.%-]+),([%d%.%-]+)$')
   count=count+1
   if not (self.catalog[tonumber(id)] and tonumber(x) and tonumber(y) and tonumber(z) and tonumber(a)) or count>self.limit then
    self:msg('Unknown save entry. Editing disabled to protect data.'); return
   end
  end
 end
 self.records={}
 for i,x,y,z,a in tostring(s or ''):gmatch('(%d+),([%d%.%-]+),([%d%.%-]+),([%d%.%-]+),([%d%.%-]+)') do
  local r={i=tonumber(i),x=tonumber(x),y=tonumber(y),z=tonumber(z),a=tonumber(a)}
  if self.catalog[r.i] and r.x and r.y and r.z and r.a and #self.records<self.limit then local good,placed=pcall(self.spawn,self,r); if not good or not placed then self:remove(r); self:msg("Restore failed ID "..r.i) end; self.records[#self.records+1]=r end
 end
 self.ready=true; self:msg('Loaded '..#self.records..' objects. B = build')
end
-- Scoped input guard: preserve Mercenaries' own mouse placement handler.
A.inputActions = {toggle_holster_qam_weapon=true, open_map=true, open_journal=true,
 open_inventory=true, open_apse_map=true, open_apse_journal=true, open_apse_inventory=true,
 toggle_torch=true, call_horse=true, whistle=true, reload=true, attack_secondary=true,
 kick=true, special_attack=true, open_apse_player=true}
function A:isBuilding()
 return self.spec ~= nil and mercenaries ~= nil and mercenaries.ActivePlacement == self.spec
end
function A:installInputGuard()
 local m=mercenaries
 if not m or not m.HandlePlacementAction then return end
 if m.HandlePlacementAction==self.inputHook then return end
 local original=m.HandlePlacementAction
 self.inputHook=function(owner,action,activation,...)
  if A:isBuilding() then
   if A.nativeActive then return true end
   if owner.TowerCancelActions and owner.TowerCancelActions[action] then
    if activation=='press' then
     A:stop(); owner._swallowInput=true; Script.SetTimerForFunction(400,'mercenaries.TowerClearInputSwallow')
    end
    return true
   end
   if owner.TowerPlaceActions[action] then
    if activation=='press' then local ok,e=pcall(A.confirmKey,A); if not ok then A:msg(tostring(e)) end end
    return true
   end
   if A.inputActions[action] then return true end
  end
  return original(owner,action,activation,...)
 end
 m.HandlePlacementAction=self.inputHook
end
function A:key(command)
 if command=='toggle' then self:toggle(); return end
 if not self:isBuilding() then return end
 if command=='inspect' then self:inspect(not self.show)
 elseif command=='delete' then self:deleteAim()
 elseif command=='flight' then self:flyToggle()
 elseif command=='home' then self:select(1470)
 elseif command=='backcat' then self:category(-1)
 elseif command=='more' then self:adjust('spacing',.25)
 elseif command=='less' then self:adjust('spacing',-.25)
 elseif command=='next' then self:step(1)
 elseif command=='prev' then self:step(-1)
 elseif command=='category' then self:category()
 elseif command=='line' then self:lineToggle()
 elseif command=='undo' then self:undo()
 elseif command=='rotate' then self.rotating=not self.rotating; self:msg(self.rotating and 'Rotation ON: mouse wheel' or 'Rotation OFF')
 elseif command=='wheel_up' and self.rotating then self:adjust('yaw',math.pi/36)
 elseif command=='wheel_down' and self.rotating then self:adjust('yaw',-math.pi/36)
 elseif command=='up' then self:adjust('height',0.1)
 elseif command=='down' then self:adjust('height',-0.1) end
end
function A:addInputAction(action)
 action=tostring(action or ''):match('^%s*([%w_]+)%s*$')
 if action then self.inputActions[action]=true; self:msg('Input blocked in editor: '..action) end
end

local function copyPos(p) return {x=p.x,y=p.y,z=p.z} end
local function wrap(n,size) return (n-1)%size+1 end
local totals={}
for i,c in ipairs(A.catalog) do totals[c[4]]=(totals[c[4]] or 0)+1; c.ordinal=totals[c[4]] end
function A:status()
 local c=self.catalog[self.index]
 return string.format('%s  %d/%d   |   #%d/%d   %s',c[4],c.ordinal,totals[c[4]],self.index,#self.catalog,c[1])
end
function A:flyOff()
 if self.fly then
  if Player and Player.OnAction==self.fly.hook then Player.OnAction=self.fly.old end
  self.fly=nil
  local ok,err=pcall(function() CryAction.ResetToNormalCamera() end)
  self:msg(ok and 'Camera released' or tostring(err))
 end
end
function A:flyToggle()
 if self.fly then self:flyOff(); return end
 if self.mapLocked or not (CryAction and CryAction.SetViewCamera and CryAction.ResetToNormalCamera and self.frameOK and Player and Player.OnAction) then self:msg('Camera API or frame hook missing'); return end
 local p,d=self:NativePose()
 if not p or not d then return end
 self.fly={p=copyPos(p),start=copyPos(player:GetWorldPos()),yaw=math.atan2(d.y,d.x),pitch=math.asin(math.max(-1,math.min(1,d.z))),keys={},seen={},old=Player.OnAction}
 local f=self.fly
 f.hook=function(actor,action,mode,value)
  if A.fly==f and A:isBuilding() then
   local k=tostring(action):lower():gsub('_','')
   if not f.seen[k] then f.seen[k]=true; System.LogAlways('[Architect] Camera action '..k..' '..tostring(mode)) end
   if k=='moveforward' or k=='moveback' or k=='movebackward' or k=='moveleft' or k=='moveright' then
    f.keys[k]=(mode=='release' or mode==2) and 0 or 1; return
   elseif k=='rotateyaw' or k=='mousex' or k=='lookyaw' then f.yaw=f.yaw-(tonumber(value) or 0)*.003; return
   elseif k=='rotatepitch' or k=='mousey' or k=='lookpitch' then f.pitch=math.max(-1.54,math.min(1.54,f.pitch-(tonumber(value) or 0)*.003)); return
   elseif k=='jump' or k=='sprint' then return end
  end
  return f.old(actor,action,mode,value)
 end
 Player.OnAction=f.hook
 self:msg('Flight TEST | WASD + mouse | V return')
end
function A:flyFrame(dt)
 local f=self.fly
 local p=player:GetWorldPos()
 if Player.OnAction~=f.hook or (p.x-f.start.x)^2+(p.y-f.start.y)^2+(p.z-f.start.z)^2>.36 then self:flyOff(); self:msg('Flight stopped: input not isolated'); return end
 local k=f.keys
 local fw=(k.moveforward or 0)-(k.moveback or k.movebackward or 0)
 local side=(k.moveright or 0)-(k.moveleft or 0)
 local step=math.min(.05,dt)*5/math.max(1,math.sqrt(fw*fw+side*side))
 local x,y=math.cos(f.yaw),math.sin(f.yaw)
 local d={x=x*math.cos(f.pitch),y=y*math.cos(f.pitch),z=math.sin(f.pitch)}
 f.p.x=f.p.x+step*(fw*d.x+side*y); f.p.y=f.p.y+step*(fw*d.y-side*x); f.p.z=f.p.z+step*fw*d.z
 if CryAction.SetViewCamera(f.p,d)==false then self:flyOff() end
end
function A:inspect(show)
 self.show=show
 for _,r in ipairs(self.records) do
  for _,id in ipairs(r.hidden or {}) do
   pcall(function() local e=System.GetEntity(id); if e then e:DrawSlot(0,show and 1 or 0) end end)
  end
 end
 self:msg(show and 'Collision markers ON' or 'Collision markers OFF')
end
function A:stop()
 if self.show then self:inspect(false) end
 self:flyOff(); self:unlock()
 local m=mercenaries
 if self.spec and m and m.ActivePlacement==self.spec then pcall(function() m:EndPlacement() end) end
 self.spec=nil; self.anchor=nil; self.rotating=false; self.line=false
 self.frameOK=false; self.waitHUD=0
 if self.hudId then pcall(System.RemoveEntity,self.hudId); self.hudId=nil end
end
function A:refresh()
 local m=mercenaries; local c=self.catalog[self.index]
 self.anchor=nil; m.PlacePos=nil; m.PlaceValid=false; m._ghostValid=nil
 self.spec.parts={{model=c[2],x=0,y=0,z=hut(c) and m.CampHouseZ or 0}}
 m:GhostBuild(self.spec.parts)
end
function A:toggle()
 local m=mercenaries
 if self.spec then self:stop(); return end
 if not self.ready then self:restore() end
 if not self.ready or not m or not m.GhostBuild or not m.HandlePlacementAction or m.ActivePlacement or m.WallBuildActive or (m.BL and m.BL.placing) then self:msg('Not ready or another placement active'); return end
 self:installInputGuard()
 self.spec={info={already='Architect',cancelled='',raised='',aim='',blocked='',limit=''},atMax=function() return false end,confirm=function() A:confirmKey() end,onCancel=function() A:stop() end}
 m.ActivePlacement=self.spec
 local ok,e=pcall(function() self:refresh(); self:ensureHUD(); self:msg(self:status()); self:pulse() end)
 if not ok then self:stop(); self:msg('Start failed '..tostring(e)) end
end
function A:pulse()
 if not self:isBuilding() then if self.spec then self:stop() end; return end
 local m=mercenaries
 local p=self:NativeTarget()
 m.PlacePos=p; m.PlaceValid=false
 if p then
  local pp=self:NativeOrigin() or player:GetWorldPos()
  m.PlaceAngle=self.fly and self.fly.yaw or math.atan2(p.y-pp.y,p.x-pp.x)
  m.PlaceValid=self:preview(m,p,self.catalog[self.index]) and #self.records<self.limit
 end
 m:GhostSetValid(m.PlaceValid)
 if not self.pending then self.pending=true; Script.SetTimerForFunction(65,'Architect.Tick') end
 self.waitHUD=(self.waitHUD or 0)+1
 if self.waitHUD==20 and not self.frameOK then self:msg('Frame hook missing; fallback HUD') end
 if self.waitHUD>=20 and not self.frameOK and System.DrawText then pcall(System.DrawText,32,115,self:status(),2,1,1,1,1) end
end
function A.Tick()
 A.pending=false
 local ok,e=pcall(A.pulse,A)
 if not ok then A:stop(); A:msg('Preview error '..tostring(e)) end
end
function A:batch(rows)
 if #rows==0 or #self.records+#rows>self.limit or mercenaries.UninstallScrubbed then self:msg('Check spacing / limit / save state'); return false end
 local cost=0
 for _,list in ipairs({self.records,rows}) do
  for _,r in ipairs(list) do
   local c=self.catalog[r.i]
   cost=cost+(hut(c) and 130 or ((c[6]=='wall' or c[6]=='short') and 18 or ((c[6]=='well' or c[6]=='fence') and 11 or (c[6]=='bed' and 2 or 1))))
  end
 end
 if cost>1200 then self:msg('Entity budget reached'); return false end
 for j,r in ipairs(rows) do
  local ok,res=pcall(self.spawn,self,r)
  if not ok or not res then
   for i=j,1,-1 do self:remove(rows[i]) end
   self:msg('Placement rolled back: '..tostring(res)); return false
  end
 end
 self.group=(self.group or 0)+1
 for _,r in ipairs(rows) do r.group=self.group; self.records[#self.records+1]=r end
 if self.show then self:inspect(true) end
 if not self:save() then
  for j=1,#rows do self:remove(table.remove(self.records)) end
  return false
 end
 return true
end
function A:confirmKey()
 if not self:isBuilding() then return end
 local m=mercenaries; local c=self.catalog[self.index]
 local p=self:NativeTarget()
 if not p then self:msg('Aim at ground'); return end
 if self.line then
  if not self.anchor then self.anchor=copyPos(p); self:msg('Start set | LMB next corner'); return end
  local rows=self:linePos(m,p,c)
  for _,r in ipairs(rows) do r.i=self.index end
  local nextAnchor=copyPos(p)
   local geo=self:lineGeometry(m,c)
   if geo and geo.length and #rows>0 then
    local dx,dy=p.x-self.anchor.x,p.y-self.anchor.y
    local d=math.sqrt(dx*dx+dy*dy)
    local t=math.min(1,#rows*self.effectiveSpacing/d)
    nextAnchor={x=self.anchor.x+dx*t,y=self.anchor.y+dy*t,z=self.anchor.z+(p.z-self.anchor.z)*t}
   end
   if self:batch(rows) then self:refresh(); self.anchor=nextAnchor; self:msg('Line +'..#rows) end
 else
  local pp=self:NativeOrigin() or player:GetWorldPos()
  local a=self.fly and self.fly.yaw or math.atan2(p.y-pp.y,p.x-pp.x)
  if self:batch({{i=self.index,x=p.x,y=p.y,z=p.z+c[3]+self.offset,a=a+self.yaw}}) and not c[6] then self:msg(c[5] and 'Prefab host / session only' or 'Placed '..c[1]) end
 end
end
function A:undo()
 if not self.ready then return end
 if self.anchor then self:refresh() end
 local last=self.records[#self.records]; if not last then return end
 local gone={}
 repeat gone[#gone+1]=table.remove(self.records)
 until not last.group or #self.records==0 or self.records[#self.records].group~=last.group
 if not self:save() then for j=#gone,1,-1 do self.records[#self.records+1]=gone[j] end; return end
 for _,r in ipairs(gone) do self:remove(r) end
 self:msg('Undo '..#gone)
end
function A:select(n)
 self.index=wrap(n,#self.catalog); local c=self.catalog[self.index]
 for j,v in ipairs(self.categories) do if v==c[4] then self.cat=j end end
 self.offset=0; self.yaw=0; self.line=false; self.anchor=nil; self.lineGap=0; self.effectiveSpacing=nil
 if c[6]=='short' then self.spacing=1 elseif c[6] then self.spacing=2 end
 if self:isBuilding() then self:refresh() end
 self:msg(self:status())
end
function A:lineToggle()
 local c=self.catalog[self.index]
 if c[5] or hut(c) or c[6]=='bed' or c[6]=='well' or c[4]=='Houses' then self:msg('Single placement only'); return end
 self.line=not self.line; self.anchor=nil
 if self:isBuilding() then self:refresh() end
 self:msg(self.line and 'LMB start / next corner' or 'Single mode')
end
function A:lineGeometry(m,c)
 if c[6] or c[4]~='Fences' then return nil end
 self.lineGeometryCache=self.lineGeometryCache or {}
 local cached=self.lineGeometryCache[c[2]]
 if cached then return cached end
 local g=m.GhostParts and m.GhostParts[1]
 local e=g and g.ent
 if e and e.GetLocalBBox then
  local ok,lo,hi=pcall(function() return e:GetLocalBBox() end)
  if ok and type(lo)=='table' and type(hi)=='table' and tonumber(lo.x) and tonumber(lo.y) and tonumber(hi.x) and tonumber(hi.y) then
   local x,y=hi.x-lo.x,hi.y-lo.y
   if x>0 and y>0 and math.max(x,y)<=30 and math.max(x,y)>=.15 and math.max(x,y)>1.35*math.min(x,y) then
    cached={length=math.max(x,y),axis=y>x and math.pi/2 or 0,cx=(lo.x+hi.x)/2,cy=(lo.y+hi.y)/2}
    self.lineGeometryCache[c[2]]=cached
    System.LogAlways(string.format('[Architect] Smart line %s length=%.3f axis=%.0f',c[1],cached.length,cached.axis*180/math.pi))
    return cached
   end
  end
 end
 -- Known perpendicular model family: fallback until local bounds are available.
 if c[1]:find('^fence_planks_a_') then return {axis=math.pi/2} end
 return nil
end
function A:linePos(m,p,c)
 local a=self.anchor; if not a then return {} end
 local dx,dy=p.x-a.x,p.y-a.y; local d=math.sqrt(dx*dx+dy*dy)
 local geo=self:lineGeometry(m,c)
 local spacing=geo and geo.length and math.max(.25,geo.length+(self.lineGap or 0)) or self.spacing
 self.effectiveSpacing=spacing
 if d>spacing*60 or d<spacing*.35 then return {} end
 local n=math.min(60,math.max(1,math.floor(d/spacing+.5))); local out={}
 local angle=math.atan2(dy,dx)-(geo and geo.axis or 0)+self.yaw
 local smart=geo and geo.length
 if smart then n=math.max(1,math.min(60,math.floor(d/spacing+.00001))) end
 for j=1,n do
  local t=smart and ((j-.5)*spacing/d) or ((j-.5)/n)
  local q={x=a.x+dx*t,y=a.y+dy*t,z=a.z+(p.z-a.z)*t}
  if smart then
   q.x=q.x-(geo.cx*math.cos(angle)-geo.cy*math.sin(angle))
   q.y=q.y-(geo.cx*math.sin(angle)+geo.cy*math.cos(angle))
  end
  if m.CampSnapToGround then local ok,v=pcall(function() return m:CampSnapToGround(q) end); if ok and v then q=v end end
  out[j]={x=q.x,y=q.y,z=q.z+c[3]+self.offset,a=angle}
 end
 return out
end
function A:preview(m,p,c)
 if not p then return false end
 if self.line and self.anchor and not c[5] then
  local poses=self:linePos(m,p,c)
  if #poses==0 then return false end
  if #m.GhostParts~=#poses then local parts={}; for j=1,#poses do parts[j]={model=c[2],x=0,y=0,z=0} end; m:GhostBuild(parts) end
  for j,r in ipairs(poses) do local g=m.GhostParts[j]; if g and g.ent then pcall(function() g.ent:SetPos({x=r.x,y=r.y,z=r.z}); g.ent:SetAngles({x=0,y=0,z=r.a}) end) end end
  return #self.records+#poses<=self.limit
 end
 m:GhostMove(p,m.PlaceAngle+self.yaw,c[3]+self.offset); return true
end
function A:step(d)
 local cat=self.catalog[self.index][4]; local n=self.index
 repeat n=(n-1+d)%#self.catalog+1 until self.catalog[n][4]==cat or n==self.index
 self:select(n)
end
function A:category(d)
 local j=wrap(self.cat+(d or 1),#self.categories)
 for i,c in ipairs(self.catalog) do if c[4]==self.categories[j] then self:select(i); self:msg(self.categories[j]..' / '..c[1]); return end end
end
function A:adjust(kind,d)
 if kind=='yaw' then self.yaw=(self.yaw+d)%(2*math.pi) elseif kind=='height' then self.offset=self.offset+d elseif kind=='spacing' then self.spacing=math.max(0.25,math.min(12,self.spacing+d)); self.lineGap=math.max(-2,math.min(12,(self.lineGap or 0)+d)) end
 self:msg(string.format('Yaw %.0f / height %.2f / spacing %.2f',self.yaw*180/math.pi,self.offset,self.spacing))
end
function A:prefabs()
 for i,c in ipairs(self.catalog) do if c[5] then System.LogAlways('[Architect] '..i..' '..c[1]) end end
end
function A:list() for i,c in ipairs(self.catalog) do if c[4]==self.categories[self.cat] then System.LogAlways('[Architect] '..i..' '..c[1]) end end end
function A:pick(v) local n=tonumber(v); if n and self.catalog[n] then self:select(n) end end
function A:search(v) v=tostring(v or ''):lower(); for i,c in ipairs(self.catalog) do if c[1]:lower():find(v,1,true) then System.LogAlways('[Architect] '..i..' '..c[1]) end end end
System.AddCCommand('arch_lock','Architect:lock()','Experimental native player map isolation')
System.AddCCommand('arch_unlock','Architect:unlock()','Restore player map')
System.AddCCommand('arch_confirm','Architect:confirmKey()','Confirm placement')
System.AddCCommand('arch_prefabs','Architect:prefabs()','List experimental prefabs')
function A:bind()
 for k,v in pairs({b='toggle',delete='delete',n='next',j='prev',k='undo',right='category',left='backcat',home='home',['end']='inspect',v='flight',pgup='more',pgdn='less',l='line',r='rotate',mwheel_up='wheel_up',mwheel_down='wheel_down',up='up',down='down'}) do
  System.ExecuteCommand('bind '..k..' arch_key_'..v)
 end
end
for _,v in ipairs({'delete','inspect','home','flight','more','less','backcat','toggle','next','prev','undo','category','line','rotate','wheel_up','wheel_down','up','down'}) do
 System.AddCCommand('arch_key_'..v,"Architect:key('"..v.."')",'Architect scoped key')
end
System.AddCCommand('arch_block_action','Architect:addInputAction(%line)','Block logged action during construction')
System.AddCCommand('arch_exit','Architect:stop()','Exit construction')

function A:OnGameplayStarted()
 self.arch133Pending=nil; pcall(function() if tonumber(System.GetCVar('arch_phys_id')) then System.SetCVar('arch_phys_id','0') end end)
 self:stop(); self.nativeActive=false; self.nativeWait=0; self:armNative(); self.npcSolid=false; self.pending=false; self.hudId=nil; self.ready=false; self.records={}; Script.SetTimerForFunction(3500,'Architect.RestoreTimer')
end
function A.RestoreTimer() A:restore() end
for k,v in pairs({arch_toggle='Architect:toggle()',arch_next='Architect:step(1)',arch_prev='Architect:step(-1)',arch_category='Architect:category()',arch_line='Architect:lineToggle()',arch_rotate='Architect:adjust("yaw",math.pi/12)',arch_rotate_back='Architect:adjust("yaw",-math.pi/12)',arch_up='Architect:adjust("height",0.1)',arch_down='Architect:adjust("height",-0.1)',arch_spacing_up='Architect:adjust("spacing",0.25)',arch_spacing_down='Architect:adjust("spacing",-0.25)',arch_pick='Architect:pick(%line)',arch_search='Architect:search(%line)',arch_undo='Architect:undo()',arch_list='Architect:list()',arch_bind='Architect:bind()'}) do System.AddCCommand(k,v,'Architect alpha') end

function A:ensureHUD()
 local ok,e=pcall(function() return System.SpawnEntity({class='ArchitectDraw',name='ArchitectHUD_'..math.random(100000,999999),position=player:GetWorldPos(),properties={object_Model='',Physics={bPhysicalize=false},bSaved_by_game=0,bSerialize=0}}) end)
 if ok and e then self.hudId=e.id else self:msg('HUD unavailable '..tostring(e)) end
end
function A:frame(dt)
 if not self:isBuilding() then return end
 if not self.frameOK then self.frameOK=true; System.LogAlways('[Architect] Frame active') end
 if self.fly then self:flyFrame(dt) end
 local c=self.catalog[self.index]
 local function row(i,s,g) System.DrawText(32,94+i*25,s,2,1,g and .83 or 1,g and .52 or 1,1) end
 row(0,'ARCHITECT 1.3.3 TEST    '..(self.nativeActive and 'NATIVE FLIGHT' or 'GROUND')..'    '..(self.line and (self.anchor and 'LINE >' or 'LINE') or 'SINGLE'),true)
 row(1,self:status())
 row(2,string.format('%s %.0f deg    Z %+.1f    Step %.2f    Placed %d    %s',self.rotating and 'ROTATE' or 'Yaw',self.yaw*180/math.pi,self.offset,(self.line and self.effectiveSpacing) or self.spacing,#self.records,mercenaries.PlaceValid and '' or 'NO TARGET'))
 row(3,'B close   J/N item   Left/Right category   R wheel',true)
 row(4,'L line   K undo   Up/Down height   PgUp/PgDn spacing   Home kits   End colliders   Del remove')
 self.life=math.max(0,(self.life or 0)-dt)
 local hint=c[5] and 'SESSION ONLY: prefab host' or (c[4]=='Houses' and 'Shell only | Home for assembled cabins' or ((c[6]=='wall' or c[6]=='short') and 'Fence preview only | invisible after placement' or ''))
 row(5,hint~='' and hint or (self.life>0 and self.note or ''),true)
end
function A:photoProbe()
 local ok,p,d=pcall(function() return System.GetViewCameraPos(),System.GetViewCameraDir() end)
 if ok and p and d then self:msg(string.format('Camera %.2f %.2f %.2f dir %.2f %.2f %.2f',p.x,p.y,p.z,d.x,d.y,d.z)) else self:msg('Camera read failed') end
end
function A:photoPlace()
 if not self.ready then self:restore() end
 if not self.ready or not mercenaries then return end
 if self:isBuilding() then self:confirmKey(); return end
 if mercenaries.ActivePlacement or mercenaries.WallBuildActive then self:msg('Other placement active'); return end
 local p=self:NativeTarget(); if not p then self:msg('No camera ray hit'); return end
 if #self.records>=self.limit then return end
 local c=self.catalog[self.index]
 local r={i=self.index,x=p.x,y=p.y,z=p.z+c[3]+self.offset,a=self.yaw}
 if self:batch({r}) then self:msg('Camera placement: '..self:status()) end
end
System.AddCCommand('arch_status','Architect:msg(Architect:status())','Catalog counter')
System.AddCCommand('arch_photo_probe','Architect:photoProbe()','Read current view camera')
System.AddCCommand('arch_photo_place','Architect:photoPlace()','Experimental camera ray placement without preview')


-- Architect 0.6: opt-in integration with Mercenaries' scoped collision manager.
A.npcSolid=false
function A:solidSegments()
 local out={}
 local m=mercenaries
 for _,r in ipairs(self.records or {}) do
  local c=self.catalog[r.i]
  if c and r.ids and #r.ids>0 then
   local function add(ax,ay,bx,by)
    local p={x=r.x,y=r.y,z=r.z}
    local a=m:HouseLocalToWorld(p,r.a,ax,ay,0)
    local b=m:HouseLocalToWorld(p,r.a,bx,by,0)
    out[#out+1]={ax=a.x,ay=a.y,bx=b.x,by=b.y}
   end
   if hut(c) then
    for _,w in ipairs(m.CampHouseWalls or {}) do add(w.ax,w.ay,w.bx,w.by) end
   elseif c[6]=='wall' or c[6]=='short' or c[6]=='fence' or c[6]=='well' then
    local half=c[6]=='short' and .5 or 1
    add(-half,0,half,0)
   end
  end
 end
 return out
end
function A:solidToggle()
 local m=mercenaries
 if not m or not m.SolidWallSegs or not m.SolidSweep then self:msg('MercSolid API unavailable'); return end
 if not self.solidHook then
  local original=m.SolidWallSegs
  self.solidHook=function(owner,...)
   local segs,box=original(owner,...)
   if not A.npcSolid or not A.ready then return segs,box end
   local extra=A:solidSegments()
   if #extra==0 then return segs,box end
   local all={}
   for _,v in ipairs(segs or {}) do all[#all+1]=v end
   for _,v in ipairs(extra) do all[#all+1]=v end
   return all,nil
  end
  m.SolidWallSegs=self.solidHook
 end
 if m.SolidWallSegs~=self.solidHook then self:msg('MercSolid hook replaced; restart game'); return end
 self.npcSolid=not self.npcSolid
 self:msg('NPC collision TEST '..(self.npcSolid and 'ON' or 'OFF'))
end
function A:deleteAim()
 if not self:isBuilding() then return end
 self:msg('Delete: camera ray')
 local p,d=self:NativePose()
 if not p or not d then return end
 local hits={}
 local ok,count=pcall(Physics.RayWorldIntersection,p,{x=d.x*60,y=d.y*60,z=d.z*60},1,7,player.id,nil,hits)
 local hit=ok and type(count)=='number' and count>0 and hits[1]
 local e=hit and hit.entity
 local id=type(e)=='table' and e.id or e
 if not id then self:msg('Delete: no physical object hit ('..tostring(count)..')'); return end
 for i,r in ipairs(self.records) do
  local found=r.id==id
  for _,v in ipairs(r.ids or {}) do if v==id then found=true; break end end
  if found then
   table.remove(self.records,i)
   if not self:save() then table.insert(self.records,i,r); return end
   self:remove(r); self:msg('Deleted '..self.catalog[r.i][1]); return
  end
 end
 self:msg('Not an Architect object')
end
System.AddCCommand('arch_npc_solid','Architect:solidToggle()','Experimental scoped NPC collision')
System.AddCCommand('arch_delete','Architect:deleteAim()','Delete aimed Architect object')

UIAction.RegisterEventSystemListener(A,'','OnGameplayStarted','OnGameplayStarted')
System.LogAlways('[Architect] 0.7 Integration TEST loaded')

-- 0.7 editor extensions
function A:aimIndex()
 local p,d=self:NativePose()
 if not p or not d then return end
 local hits={}
 local ok,n=pcall(Physics.RayWorldIntersection,p,{x=d.x*60,y=d.y*60,z=d.z*60},1,7,player.id,nil,hits)
 local e=ok and type(n)=='number' and n>0 and hits[1] and hits[1].entity
 local id=type(e)=='table' and e.id or e
 if not id then return end
 for i,r in ipairs(self.records) do
  if r.id==id then return i end
  for _,v in ipairs(r.ids or {}) do if v==id then return i end end
 end
end
function A:grab(copy)
 if not self:isBuilding() then return end
 local i=self:aimIndex()
 local r=i and self.records[i]
 if not r then self:msg('Aim at a physical Architect object'); return end
 if self.catalog[r.i][5] then self:msg('Prefab editing disabled'); return end
 self:select(r.i)
 self.editSource=not copy and r or nil
 self.yaw=r.a-(mercenaries.PlaceAngle or 0)
 self:msg(copy and 'Copy: LMB place' or 'Move: LMB confirm / RMB cancel')
end
local confirm07=A.confirmKey
function A:confirmKey()
 local old=self.editSource
 if not old then return confirm07(self) end
 if not self:isBuilding() then return end
 local idx
 for i,r in ipairs(self.records) do if r==old then idx=i; break end end
 if not idx then self.editSource=nil; return end
 local p=self:NativeTarget()
 if not p then return end
 local c=self.catalog[old.i]
 local pp=self:NativeOrigin() or player:GetWorldPos()
 local a=math.atan2(p.y-pp.y,p.x-pp.x)
 local r={i=old.i,x=p.x,y=p.y,z=p.z+c[3]+self.offset,a=a+self.yaw,group=old.group}
 local ok,result=pcall(self.spawn,self,r)
 if not ok or not result then self:remove(r); self:msg('Move failed; original retained'); return end
 self.records[idx]=r
 if not self:save() then self.records[idx]=old; self:remove(r); return end
 self:remove(old); self.editSource=nil
 if self.show then self:inspect(true) end
 self:msg('Moved '..c[1])
end
local select07=A.select
function A:select(n) self.editSource=nil; return select07(self,n) end
local stop07=A.stop
function A:stop() self.editSource=nil; return stop07(self) end
local line07=A.lineToggle
function A:lineToggle() self.editSource=nil; return line07(self) end
function A:catalogPage(query,page)
 query=tostring(query or ''):lower()
 local found={}
 for i,c in ipairs(self.catalog) do
  if (c[1]..' '..c[4]):lower():find(query,1,true) then found[#found+1]=i end
 end
 local pages=math.max(1,math.ceil(#found/20))
 page=math.max(1,math.min(pages,tonumber(page) or 1))
 System.LogAlways('[Architect] Search '..query..' page '..page..'/'..pages)
 for j=(page-1)*20+1,math.min(page*20,#found) do
  local i=found[j]; System.LogAlways(string.format('[Architect] %d | %s | %s',i,self.catalog[i][4],self.catalog[i][1]))
 end
end
System.AddCCommand('arch_grab','Architect:grab(false)','Move aimed object')
System.AddCCommand('arch_copy','Architect:grab(true)','Copy aimed object')
System.AddCCommand('arch_catalog','Architect:catalogPage(%line,1)','Search catalog')
System.AddCCommand('arch_cancel_edit','Architect.editSource=nil','Cancel move')

-- 1.1 native bridge. CVar values are integer snapshots written by the ASI.
local readErrors={}
local function nativeRead(name)
 local ok,v=pcall(function() return System.GetCVar('arch_native_'..name) end)
 local n=ok and tonumber(v) or nil
 if n==nil then
  if not readErrors[name] then
   readErrors[name]=true
   System.LogAlways('[Architect] Native CVar read failed: '..name..' type='..type(v)..' value='..tostring(v))
  end
 elseif readErrors[name] then
  readErrors[name]=nil
  System.LogAlways('[Architect] Native CVar recovered: '..name)
 end
 return n
end
function A:NativePose()
 if not self.nativeActive then return System.GetViewCameraPos(),System.GetViewCameraDir() end
 local x,y,z=nativeRead('x'),nativeRead('y'),nativeRead('z')
 local dx,dy,dz=nativeRead('dx'),nativeRead('dy'),nativeRead('dz')
 if not (x and y and z and dx and dy and dz) then return end
 return {x=x/1000,y=y/1000,z=z/1000},{x=dx/1000000,y=dy/1000000,z=dz/1000000}
end
function A:NativeOrigin() local p=self:NativePose(); return p end
function A:NativeTarget()
 if not self.nativeActive then return mercenaries:TowerLookedAtPos() end
 local p,d=self:NativePose()
 if not p or not d then return end
 local hits={}
 local ok,n=pcall(Physics.RayWorldIntersection,p,{x=d.x*100,y=d.y*100,z=d.z*100},2,ent_terrain+ent_static,player.id,nil,hits)
 if ok and n and n>0 and hits[1] then return hits[1].pos end
end
local commands={'place','cancel','next','prev','cat','backcat','up','down','rotate','undo','line','delete','more','less','home','inspect','wheel_up','wheel_down'}
local previous={}
function A:NativePoll()
 local activeValue=nativeRead('active')
 local state=tostring(activeValue)
 if self.nativeLastState~=state then
  self.nativeLastState=state
  System.LogAlways('[Architect] Native active CVar='..state)
 end
 if activeValue==nil then return end
 local enabled=activeValue==1
 if not enabled then
  if self.nativeActive then self:stop() end
  self.nativeActive=false
  for _,cmd in ipairs(commands) do previous[cmd]=nativeRead(cmd) end
  return
 end
 if not self.nativeActive or not self:isBuilding() then
  if not self.ready or not player then return end
  -- after a failed start wait about 1 s before the next attempt
  if (self.nativeWait or 0)>0 then self.nativeWait=self.nativeWait-1; return end
  if self.spec then self:stop() end
  self.nativeActive=true
  local p,d=self:NativePose()
  if not p or not d then self.nativeActive=false; self.nativeWait=20; self:msg('Native pose unavailable'); return end
  System.LogAlways(string.format('[Architect] Native pose %.3f %.3f %.3f dir %.4f %.4f %.4f',p.x,p.y,p.z,d.x,d.y,d.z))
  System.LogAlways('[Architect] Native flight detected, opening editor')
  self:toggle()
  if not self:isBuilding() then self.nativeActive=false; self.nativeWait=20; self:msg('Native editor start failed; retry scheduled') else System.LogAlways('[Architect] Native editor opened') end
  for _,cmd in ipairs(commands) do previous[cmd]=nativeRead(cmd) end
  return
 end
 for _,cmd in ipairs(commands) do
  local n=nativeRead(cmd)
  local old=previous[cmd]
  previous[cmd]=n
  if n and old and n>old then
   for j=1,math.min(n-old,8) do
    if cmd=='place' then self:pulse(); if mercenaries.PlaceValid then self:confirmKey() end
    elseif cmd=='cancel' then self.editSource=nil; self.anchor=nil; self:refresh()
    else self:key(cmd=='cat' and 'category' or cmd) end
   end
  end
 end
end
function A.NativeTimer()
 -- schedule the next tick first, so an error below cannot end the chain
 A.nativeTimer=Script.SetTimerForFunction(50,'Architect.NativeTimer')
 local ok,e=pcall(A.NativePoll,A)
 if not ok then A:msg('Native bridge error: '..tostring(e)); A:stop(); A.nativeActive=false; A.nativeWait=20 end
end
-- level and save loading drops script timers, so OnGameplayStarted calls this again
function A:armNative()
 if self.nativeTimer then pcall(Script.KillTimer,self.nativeTimer) end
 self.nativeLastState=nil
 self.nativeTimer=Script.SetTimerForFunction(50,'Architect.NativeTimer')
 System.LogAlways('[Architect] Native bridge timer armed')
end
A:armNative()
System.LogAlways('[Architect] 1.1.6 native bridge diagnostics loaded')

-- 1.2: imported static building assemblies; original catalogue IDs retained.
A.buildingParts={}
local function addBuilding(label,category,parts)
 local i=#A.catalog+1; A.catalog[i]={label,parts[1][1],0,category,nil,"building12"}; A.buildingParts[i]=parts
 totals[category]=(totals[category] or 0)+1; A.catalog[i].ordinal=totals[category]
end
A.categories[#A.categories+1]="Complete Houses TEST"
addBuilding("15_italian_court","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_tower_small.cgf",0,0,14.2916,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_b_wood_b.cgf",13.3073,-14.2133,0.5038,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_a_building_1.cgf",-2.049,16.8866,10.0804,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/court_int_e.cgf",2.0619,-9.9843,0.5038,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/court_int_b.cgf",-7.27,24.0082,0.5038,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/court_int_d.cgf",-12.8295,-0.9947,0.5038,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_b_wall.cgf",32.7762,-18.7067,0.5038,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/court_int_f.cgf",11.4831,-20.1267,0.5038,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_b_wood_a.cgf",32.7762,-18.7067,0.5038,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_a_building_2.cgf",-10.395,-6.3377,10.0804,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_b_tower.cgf",39.8584,-5.5301,0.5038,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/court_int_c.cgf",-4.7104,3.7851,0.5038,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_roofs_main_a.cgf",5.5421,13.6685,24.5101,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_roofs_main_b.cgf",-4.0495,1.8945,24.5101,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_d.cgf",12.6176,18.7145,0.5038,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_roofs_main_c.cgf",2.7294,-2.646,24.5101,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_roofs_main_e.cgf",40.2173,-12.0657,24.5101,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_roofs_main_f.cgf",4.266,-9.9099,24.5101,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_variations_b.cgf",-3.916,-11.6922,11.3587,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_roofs_main_d.cgf",6.6252,-9.9098,24.5101,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_a_building_3.cgf",10.2061,-14.3899,10.0804,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_smalltower.cgf",48.8163,-9.5697,13.614,0,0,1.60727375,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_smalltower.cgf",44.8957,-13.7733,13.614,0,0,-0.0333355467,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_smalltower.cgf",38.9838,-8.3917,13.614,0,0,-1.5343189,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_smalltower.cgf",43.0177,-4.1331,13.614,0,0,3.10825711,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/court_gate.cgf",-10.0415,14.5136,4.4122,0,0,0,1,1,1},
{"objects/intermediates/elements/balcony_vlasska.cgf",-13.045,6.9226,14.5367,1.56820042,7.96680492e-08,-2.18353671,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-4.102,25.3745,10.743,1.56835563,-1.48197942e-07,-2.5271646,1.0215,0.967,0.66935},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-16.1057,-8.7147,11.9042,1.56979826,7.38223847e-07,-1.38872293,1.0215,1.0194,0.66935},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-10.0183,21.1463,10.7429,1.5697976,-6.53914556e-07,-2.5271646,1.0215,0.967,0.66935},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-6.7481,23.4999,10.743,1.56836727,-8.73511672e-07,-2.5271646,1.0215,0.967,0.66935},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",2.9668,14.1365,10.7403,1.56979761,1.74794206e-07,0.852901873,1,0.94665,0.66862},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",0.7645,11.6409,10.7403,1.56979761,1.74794206e-07,0.852901873,1,0.94665,0.66616},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-1.8026,8.7127,10.6435,1.56979761,1.74794206e-07,0.852901873,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-13.529,-12.0381,11.9052,1.56979708,5.34759906e-07,-0.680027075,1.0215,1.0194,0.67784},
{"objects/intermediates/elements/toilet_castle_smallwindow.cgf",-16.6449,-5.9975,9.5941,1.56737588,-7.89432128e-07,-1.38739712,1,1.05749,1},
{"objects/intermediates/elements/window_vlasska-a.cgf",-1.4324,-1.1487,16.287,1.57079633,0,-2.61642076,1,1,1},
{"objects/intermediates/elements/window_vlasska-a.cgf",0.7863,-2.9032,16.287,1.57079633,0,1.29080872,1,1,1},
{"objects/intermediates/elements/window_vlasska-a.cgf",-0.2808,-1.0003,16.287,1.57079633,0,2.88136508,1,1,1},
{"objects/intermediates/elements/window_vlasska-a.cgf",0.6528,-1.7083,16.287,1.57079633,0,2.0959668,1,1,1},
{"objects/intermediates/elements/window_vlasska-a.cgf",-2.1499,-2.1134,16.287,1.57079633,0,-1.831024,1,1,1},
{"objects/intermediates/elements/window_vlasska-b.cgf",-3.1804,-2.6868,15.3975,1.56805183,-2.06119936e-08,2.88737105,1.44505,1.44505,1.44505},
{"objects/intermediates/elements/window_vlasska-b.cgf",1.4674,-3.8945,15.3975,1.56805183,-2.06119936e-08,2.88737105,1.44505,1.44505,1.44505},
{"objects/intermediates/elements/window_vlasska-b.cgf",2.2872,-9.408,15.5918,1.56805131,-9.93117513e-07,1.31657311,1.21523,1.21523,1.44505},
{"objects/intermediates/elements/window_vlasska-b.cgf",-6.1726,-16.7803,13.5735,1.56805145,-3.1478242e-07,-0.514929238,1.44505,1.44505,1.44505},
{"objects/intermediates/elements/doorway_portal.cgf",2.9306,14.0746,5.4776,1.57026976,-2.50860051e-07,0.851857632,1,1,1.32499},
{"objects/intermediates/elements/doorway_portal.cgf",0.4224,11.2158,5.4991,1.57026976,-7.10435568e-07,0.85011208,1,1,1.32041},
{"objects/intermediates/elements/doorway_portal-b.cgf",5.3361,16.8231,5.4961,1.57019309,-4.40668158e-07,0.844033046,1,1,1.31711},
{"objects/intermediates/elements/window_vlasska-c.cgf",-6.7009,2.3889,22.7064,1.56960907,6.27300061e-08,0.958298804,0.83041,1,1},
{"objects/intermediates/elements/window_vlasska-c.cgf",-13.0103,6.9343,22.6848,1.56960907,6.27300061e-08,-2.18329385,0.89032,1,1},
{"objects/intermediates/elements/window_vlasska-c.cgf",-11.3407,9.3106,22.6848,1.56960907,6.27300061e-08,-2.18329385,0.89032,1,1},
{"objects/intermediates/elements/window_vlasska-c.cgf",-5.1116,4.6508,22.7064,1.56960907,6.27300061e-08,0.958298804,0.83041,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",-4.9937,13.4507,9.0578,8.38140501e-08,5.75846764e-05,2.43509233,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",17.5277,-10.9309,13.8362,-0.000760262588,-5.78519509e-07,-3.09049511,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",13.2284,-11.1528,13.8362,-0.000760262588,-5.78519509e-07,-3.09049511,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-k_60.cgf",46.926,-11.7305,5.078,1.56474878,-5.62415786e-07,0.811378519,1.27453,1.27453,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_roof_element_b.cgf",2.4013,29.8235,19.8419,0,-0,-2.49424874,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_roof_element_b.cgf",-5.67,22.6635,23.3643,0,-0,-2.54660943,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_roof_element_b.cgf",-8.0914,22.453,19.8419,0,-0,-2.49424874,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_roof_element_b.cgf",4.1545,15.6281,19.8419,0,0,0.874235172,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_roof_element_b.cgf",1.2028,12.3044,19.8419,0,0,0.874235172,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_roof_element_b.cgf",1.8639,14.768,23.3643,0,0,0.821874865,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_roof_element_b.cgf",-16.0106,-7.159,19.7701,0,0,-1.41214621,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_roof_element_b.cgf",-4.4679,25.0276,19.8419,0,-0,-2.49424874,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_roof_element_a.cgf",20.8786,-14.7425,19.7,0,0,1.65963388,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_roof_element_a.cgf",16.3034,-11.6832,19.7,0,-0,-3.10511464,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_roof_element_a.cgf",10.2355,-11.8891,19.7,0,-0,-3.10511464,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_roof_element_c.cgf",-12.1703,8.3539,27.9273,0,-0,-2.23245097,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_roof_element_c.cgf",-6.0445,3.3131,27.9273,0,0,0.909142562,1,1,1},
{"objects/intermediates/elements/window_townhouse-a_bars_a.cgf",4.6847,15.977,4.862,0.363422577,1.57019246,-0.363422577,1.26,1.26,1.65955},
{"objects/intermediates/elements/window_townhouse-a_bars_a.cgf",5.1752,16.5684,7.1353,0.363422577,1.57019246,-0.363422577,1.0458,1.0458,1.37743},
{"objects/intermediates/elements/window_townhouse-a_bars_a.cgf",5.6479,17.0691,4.862,0.363422577,1.57019246,-0.363422577,1.26,1.26,1.65955},
{"objects/intermediates/elements/window_townhouse-a_bars_a.cgf",2.2531,13.1999,4.862,0.363422577,1.57019246,-0.363422577,1.26,1.26,1.65955},
{"objects/intermediates/elements/window_townhouse-a_bars_a.cgf",0.2621,10.9961,7.1354,0.363422577,1.57019246,-0.363422577,1.0458,1.0458,1.37743},
{"objects/intermediates/elements/window_townhouse-a_bars_a.cgf",2.757,13.8416,7.1354,0.363422577,1.57019246,-0.363422577,1.0458,1.0458,1.37743},
{"objects/intermediates/elements/window_townhouse-a_bars_a.cgf",-0.2459,10.3582,4.8621,0.363422577,1.57019246,-0.363422577,1.26,1.26,1.65955},
{"objects/intermediates/elements/doorway_blocks_a.cgf",5.9308,-16.1377,1.3656,1.5706231,1.20076637e-06,-1.6608858,1,1.0778,1},
{"objects/intermediates/elements/doorway_blocks_a.cgf",11.1733,-15.2451,1.324,1.57062214,-4.95673983e-07,-1.66837704,1.0696,1.06127,0.7713},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",20.2213,-19.0491,15.7968,1.56979789,7.7933197e-07,0.00439396515,1.0665,1.13965,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-9.7767,14.368,16.7135,1.56831225,-3.2362986e-07,-2.28840976,1.0665,1.13965,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",17.6008,-19.0606,15.7968,1.56979789,7.7933197e-07,0.00439396515,1.0665,1.13965,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",3.1448,14.3558,16.6908,1.5697982,1.46299287e-06,0.85290316,1.0665,1.13965,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",14.9316,-19.0724,15.7968,1.56979789,7.7933197e-07,0.00439396515,1.0665,1.13965,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",19.0805,-10.5883,11.1103,1.56979753,4.32419928e-08,-3.08769469,1.0665,1.13965,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-1.6248,8.9479,16.6908,1.5697982,1.46299287e-06,0.85290316,1.0665,1.13965,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",15.6885,-19.0416,10.6727,1.56979789,1.4534193e-07,0.0031239986,1.0665,1.13965,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",12.1274,-10.9387,11.1106,1.56979741,-2.59756244e-07,-3.07980994,1.0665,1.13965,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",0.8218,11.7166,16.6908,1.5697982,1.46299287e-06,0.85290316,1.0665,1.13965,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-16.8172,-3.3606,11.9035,1.56831229,5.14264163e-07,-1.55911025,1.0665,1.13965,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-7.6003,22.8539,16.7252,1.56831268,1.24272059e-07,-2.52716282,1.0665,1.13965,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",5.3042,16.8303,16.6908,1.5697982,1.46299287e-06,0.85290316,1.0665,1.13965,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",4.9869,-10.8871,16.5087,1.56979699,-1.37790839e-06,3.05390027,1.0665,1.13965,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",10.462,-19.0971,10.652,1.56979789,7.7933197e-07,0.00439396515,1.0665,1.13965,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-10.2436,20.9413,16.7251,1.56831268,1.24272059e-07,-2.52716282,1.0665,1.13965,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",10.4564,-19.092,15.7968,1.56979789,7.7933197e-07,0.00439396515,1.0665,1.13965,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-16.1368,-8.601,16.5246,1.56831311,-1.71404202e-07,-1.38946877,0.9107,0.97316,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-16.8054,-3.3373,16.5261,1.56831332,-4.31192199e-07,-1.56550531,0.9107,0.97316,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-5.0366,-0.7759,16.2418,1.56979717,3.42291939e-07,2.09590979,0.91507,0.97783,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",19.8068,-19.0514,10.6727,1.56979789,2.35898134e-07,-0.00236032407,1.0665,1.13965,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-13.4949,-12.0527,16.5255,1.56831238,4.36759951e-07,-0.686002599,0.9107,0.97316,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-4.8161,24.8183,16.7252,1.56831268,1.24272059e-07,-2.52716282,1.0665,1.13965,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",5.3172,16.8341,10.7403,1.5697982,1.46299287e-06,0.85290316,1.0665,1.13965,1},
{"objects/intermediates/elements/window_townhouse-f.cgf",-5.0436,-0.7611,11.7556,1.57079633,0,2.09470593,1.04838,1.04838,0.98894},
{"objects/intermediates/elements/doorway_townhouse-d_60.cgf",9.7253,-11.0482,5.5289,1.56536145,8.42860402e-08,-3.07649738,1,1,1.02296},
{"objects/intermediates/elements/doorway_townhouse-f_100.cgf",-13.0383,6.913,15.3041,1.56835721,-8.6466473e-07,-2.18025889,1.0064,1.07689,1.01656},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",-5.1555,4.5823,19.5777,1.56856027,-1.27274026e-07,0.961124372,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",1.3536,-3.8189,7.0065,1.56855965,9.04580152e-07,2.89008397,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",-11.2252,9.5455,16.2262,1.56855956,4.09680296e-07,-2.17603973,1.08046,1.08046,1.02999},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",-3.0199,-2.6951,7.0065,1.56855965,9.04580152e-07,2.89008397,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-f_60.cgf",16.8207,-10.6969,15.2063,1.56985415,-2.26451855e-07,-3.09103339,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-f_60.cgf",12.4341,-10.9187,15.128,1.57003526,1.05754991e-06,-3.0904958,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-f_60.cgf",5.8556,-10.9247,10.2254,1.57080769,-8.83521945e-07,3.04801819,1,1,1.02241},
{"objects/intermediates/elements/doorway_blocks_c.cgf",3.4436,26.8669,10.155,1.56882681,7.06872024e-07,-0.941349136,1,1,1},
{"objects/intermediates/elements/doorway_blocks_c.cgf",3.4532,26.8739,16.1927,1.56882681,7.06872024e-07,-0.941349136,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-c_100.cgf",-5.3871,4.2398,15.2481,1.56916946,5.61844137e-07,0.958310197,1,1,1.02066},
{"objects/intermediates/elements/doorway_townhouse-c_100.cgf",-3.4493,6.8645,15.4307,1.57073746,6.76156003e-07,0.864297289,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-c_100.cgf",-9.2871,2.8344,15.2789,1.57079498,-4.25484287e-07,2.53039833,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-c_100.cgf",3.5304,20.9013,10.2127,1.57079819,-7.24531666e-07,-0.829400738,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-c_60.cgf",-0.4182,-12.4693,10.2253,1.57079233,-1.90379892e-07,1.47557038,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",13.3955,-13.7907,5.2118,1.57094433,5.52780024e-07,-1.57826634,1,1,0.98063},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",7.7696,-13.0657,5.1715,1.57071023,-1.38000056e-10,1.47783686,1,1.02793,0.98707},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",43.8073,-12.7964,10.2232,1.56543594,4.34239982e-08,-0.744143294,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/court_stairs.cgf",-4.7104,3.7851,0.5038,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_100.cgf",-5.3269,14.1738,10.4647,1.57079765,4.99461918e-07,2.41967179,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_100.cgf",21.9731,-15.9266,10.5327,1.57032876,-6.16705851e-07,1.66657993,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_100.cgf",-5.128,4.6089,9.7672,1.57032952,-1.46155904e-07,0.95647711,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_100.cgf",-6.2777,-7.3651,11.5225,1.57032872,-9.27651692e-07,-1.82347394,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_100.cgf",-7.4701,-10.4287,5.5033,1.57078926,9.67540776e-08,-1.82722341,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_100.cgf",3.557,22.313,16.5236,1.57032836,3.35058091e-07,2.31578117,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_100.cgf",-8.5378,-8.1328,5.5033,1.57079005,7.90583097e-07,1.17795539,1,1,1},
{"objects/intermediates/elements/window_townhouse-h_60.cgf",-13.0674,1.2294,27.1612,1.57079633,0,-2.00911691,0.63437,0.62491,1},
{"objects/intermediates/elements/window_townhouse-h_60.cgf",-13.089,0.6859,27.1612,1.57079633,0,-1.20568966,0.63437,0.62491,1},
{"objects/intermediates/elements/window_townhouse-h_60.cgf",-12.1164,1.5841,27.1612,1.57079633,0,2.70245239,0.63437,0.62491,1},
{"objects/intermediates/elements/window_townhouse-h_60.cgf",-11.7654,0.6394,27.1612,1.57079752,-7.6552571e-07,1.14398514,0.63437,0.62491,1},
{"objects/intermediates/elements/window_townhouse-h_60.cgf",-12.1877,0.2585,27.1612,1.57103907,9.69399405e-09,0.3512895,0.63437,0.62491,1},
{"objects/intermediates/elements/window_townhouse-h_60.cgf",-11.7489,1.1862,27.1612,1.57079633,0,1.92373947,0.63437,0.62491,1},
{"objects/intermediates/elements/window_townhouse-h_60.cgf",-12.724,0.291,27.1612,1.57079633,0,-0.427761223,0.63437,0.62491,1},
{"objects/intermediates/elements/window_townhouse-h_60.cgf",-12.6565,1.6075,27.1612,1.5694808,2.64696172e-07,-2.79109854,0.63437,0.62491,1},
{"objects/intermediates/elements/doorway_townhouse-b_60.cgf",6.5648,-15.0098,10.5373,1.57080232,2.86673961e-07,-1.66639071,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_60.cgf",2.2614,-9.4582,10.5076,1.5668288,-1.2941399e-07,1.31445556,1,1,1.23818},
{"objects/intermediates/elements/doorway_townhouse-b_60.cgf",22.0447,-16.5592,5.5186,1.57772031,5.27536454e-07,1.66657955,1,1,1.0946},
{"objects/intermediates/elements/doorway_townhouse-b_60.cgf",-8.9874,-3.3855,11.5247,1.57079909,6.1084348e-07,2.70623077,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",6.6442,26.1175,17.0604,1.56974005,-3.16392197e-07,2.18974741,1,1,1.03573},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",2.3903,-19.9711,11.4591,1.56689513,0.00075119926,-0.0865360911,1.20963,1.20963,1.04115},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",0.3626,28.5404,16.8235,1.56689517,0.000750712776,-2.51584319,1.30015,1.30015,0.93285},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-5.9292,0.0692,7.5439,1.56974139,1.45350018e-07,2.094597,1.29025,1.29025,1.29025},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",4.3728,-20.1481,17.0914,1.56689431,0.000750073145,-0.0914906983,1.30015,1.30015,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-9.1955,15.0661,10.6655,1.56689421,0.00075061629,-2.29900575,0.99192,0.99192,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",8.5018,23.5097,17.0604,1.56974005,-3.16392197e-07,2.18974741,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-12.0242,8.3443,19.8043,1.56689391,0.000749700126,-2.17567234,1.25838,1.25838,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-10.7157,13.3433,10.6638,1.56689421,0.00075061629,-2.29900575,0.99192,0.99192,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",41.0053,-6.2164,10.3859,1.57047897,-2.39364226e-07,-2.32746622,1.57166,1.37032,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",9.4345,22.2003,17.0604,1.56974005,-3.16392197e-07,2.18974741,1,1,0.98806},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-13.5205,-12.0482,7.4264,1.56689475,0.00075023388,-0.675745435,1.30014,1.30014,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",46.8961,-11.6895,10.4577,1.55898657,-6.34521311e-07,0.814236072,1.30014,1.30014,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-5.2071,-17.3597,7.5078,1.56689438,0.000749644286,-0.526668468,1.30015,1.30015,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",7.5767,24.8085,17.0604,1.56974005,-3.16392197e-07,2.18974741,1,1,1.02789},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-5.6036,3.916,12.3733,1.56974001,-4.49384225e-07,0.956382252,1.29025,1.29025,1.29025},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",0.3556,28.5556,12.605,1.56689517,0.000750712776,-2.51584319,1.30014,1.30014,0.96054},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-11.6867,8.8391,12.8068,1.56689391,0.000749700126,-2.17567234,1.25838,1.25838,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",46.1084,-12.4828,13.9715,1.56973989,-2.4824994e-07,0.820211713,1.30014,1.30014,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",0.5988,-19.7784,17.0942,1.56689431,0.000750073145,-0.0914906983,1.30015,1.30015,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-7.0974,23.2274,6.2657,1.56689517,0.000750712776,-2.51584319,1.30014,1.30014,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-12.0149,8.3991,10.0391,1.56689391,0.000749700126,-2.17567234,0.99192,0.99192,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",47.6491,-10.8546,13.9715,1.56973876,4.511198e-07,0.826439707,1.30015,1.30015,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-10.1806,-14.4918,7.425,1.56689438,0.000749644286,-0.526668468,1.30015,1.30015,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-5.5429,3.9913,5.57,1.57073244,-2.48004008e-07,0.95913058,1.17778,1.17778,1},
{"objects/intermediates/elements/window_townhouse-d-v2_60.cgf",16.0828,-19.0631,7.7396,1.57047813,2.9114998e-07,0.00182999252,1.1,1.1,1},
{"objects/intermediates/elements/window_townhouse-d-v2_60.cgf",14.9741,-10.7675,7.255,1.57047802,-4.53228145e-07,-3.09111966,1.1,1.1,0.60598},
{"objects/intermediates/elements/window_townhouse-d-v2_60.cgf",19.376,-10.5427,7.2659,1.56689524,0.000750626473,-3.09112247,1.1,1.1,0.60313},
{"objects/intermediates/elements/window_townhouse-d-v2_60.cgf",19.7958,-19.0692,7.7128,1.56689378,0.000750280098,0.00183136088,1.1,1.1,1},
{"objects/manmade/task_specific_props/stone_industry/stonecutting/stone_granite_fine_01.cgf",3.3212,14.7538,3.1436,3.14159265,0,-0.736703146,0.9374,1.09,1.09},
{"objects/manmade/task_specific_props/stone_industry/stonecutting/stone_granite_fine_01.cgf",0.8144,11.8943,3.1436,3.14159265,0,-0.748920197,0.9374,1.09,1.09},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_variations_a.cgf",-1.4684,17.9206,11.3587,0,0,0,1,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-11.4074,9.2596,25.7632,1.57079442,-6.03630589e-07,0.957604294,1,1,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",47.4055,-11.1707,16.7479,1.57079446,-7.30207645e-07,-2.31828516,1,1,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",40.2767,-6.5741,16.7479,1.57079446,-7.30207645e-07,-2.31828516,1,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-12.2058,8.1249,25.7632,1.57079442,-6.03630589e-07,0.957604294,1,1,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",46.5457,-12.0983,16.7479,1.57079446,-7.30207645e-07,-2.31828516,1,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-5.0688,4.3003,25.7632,1.57079442,-6.03630589e-07,0.957604294,1,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-5.7527,3.3283,25.7632,1.57079442,-6.03630589e-07,0.957604294,1,1,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",41.1366,-5.6465,16.7479,1.57079446,-7.30207645e-07,-2.31828516,1,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-6.4394,2.3526,25.7632,1.57079442,-6.03630589e-07,0.957604294,1,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-12.9895,7.0112,25.7632,1.57079442,-6.03630589e-07,0.957604294,1,1,1},
})
addBuilding("15_italian_court_b","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_c_1.cgf",0,0,2.0403,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_c_2.cgf",23.8792,-15.6443,2.0403,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_c_int_o.cgf",23.085,-24.2451,1.7402,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_c_int_d.cgf",-2.6391,-0.1542,1.7402,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_c_int_m.cgf",23.3252,-15.9866,1.7402,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_c_int_c.cgf",-6.8022,-0.7766,1.7402,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_c_int_e.cgf",1.4767,0.0443,1.7402,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_c_int_b.cgf",-10.7882,-1.4733,1.7402,0,0,0,1,1,1},
{"objects/manmade/common_fixtures/doors/lvl4_door_b_static.cgf",17.7445,-19.0091,0.0146,0,0,1.57236752,1,1,1},
{"objects/manmade/common_fixtures/doors/lvl4_door_b_static.cgf",15.5509,-3.6676,1.9641,0,-0,-3.08766209,1,1,0.91},
{"objects/manmade/common_fixtures/doors/lvl4_door_b_static.cgf",17.734,-8.4803,1.9641,0,0,1.57236752,1,1,0.91},
{"objects/manmade/common_fixtures/doors/lvl4_door_b_static.cgf",17.7445,-29.5652,0.0146,0,0,1.57236752,1,1,1},
{"objects/manmade/common_fixtures/doors/lvl4_door_b_static.cgf",17.735,-12.0001,1.9641,0,0,1.57236752,1,1,0.91},
{"objects/manmade/common_fixtures/doors/lvl4_door_b_static.cgf",-12.9195,-6.8905,1.9641,0,-0,-2.9698516,1,1,0.91},
{"objects/manmade/common_fixtures/doors/lvl4_door_b_static.cgf",17.735,-12.0001,0.0146,0,0,1.57236752,1,1,1},
{"objects/manmade/common_fixtures/doors/lvl4_door_b_static.cgf",8.2133,-4.128,0.0146,0,-0,-3.08068122,1,1,1},
{"objects/manmade/common_fixtures/doors/lvl4_door_b_static.cgf",8.2133,-4.128,1.9641,0,-0,-3.08068122,1,1,0.91},
{"objects/manmade/common_fixtures/doors/lvl4_door_b_static.cgf",17.7096,-5.1422,1.9641,0,0,1.57236752,1,1,0.91},
{"objects/manmade/common_fixtures/doors/lvl4_door_b_static.cgf",17.734,-8.4803,0.0146,0,0,1.57236752,1,1,1},
{"objects/manmade/common_fixtures/doors/lvl4_door_b_static.cgf",17.7096,-5.1422,0.0146,0,0,1.57236752,1,1,1},
{"objects/manmade/common_fixtures/doors/lvl4_door_b_static.cgf",11.8432,-3.8605,0.0146,0,-0,-3.08068122,1,1,1},
{"objects/manmade/common_fixtures/doors/lvl4_door_b_static.cgf",17.7611,-26.0297,0.0146,0,0,1.57236752,1,1,1},
{"objects/manmade/common_fixtures/doors/lvl4_door_b_static.cgf",15.5509,-3.6676,0.0146,0,-0,-3.08766209,1,1,1},
{"objects/manmade/common_fixtures/doors/lvl4_door_b_static.cgf",-12.9195,-6.8905,0.0146,0,-0,-2.9698516,1,1,1},
{"objects/manmade/common_fixtures/doors/lvl4_door_b_static.cgf",11.8432,-3.8605,1.9641,0,-0,-3.08068122,1,1,0.91},
{"objects/manmade/common_fixtures/doors/lvl4_door_b_static.cgf",4.7003,-4.2998,1.9641,0,-0,-3.08068122,1,1,0.91},
{"objects/manmade/common_fixtures/doors/lvl4_door_b_static.cgf",17.7445,-29.5652,1.9641,0,0,1.57236752,1,1,0.91},
{"objects/manmade/common_fixtures/doors/lvl4_door_b_static.cgf",17.7445,-19.0091,1.9641,0,0,1.57236752,1,1,0.91},
{"objects/manmade/common_fixtures/doors/lvl4_door_b_static.cgf",4.7003,-4.2998,0.0146,0,-0,-3.08068122,1,1,1},
{"objects/manmade/common_fixtures/doors/lvl4_door_b_static.cgf",17.7611,-26.0297,1.9641,0,0,1.57236752,1,1,0.91},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_shields.cgf",11.3631,-7.2106,-2.5726,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_portal2.cgf",-9.1398,-6.4513,2.4609,1.56300791,2.31680093e-08,0.18767136,1,1,1},
{"objects/intermediates/elements/doorway_portal2.cgf",17.4836,-5.3455,2.4945,1.55951726,-1.39669925e-07,-1.56816128,1,1,1},
{"objects/intermediates/elements/doorway_portal2.cgf",17.4987,-19.2164,2.4572,1.56126127,-1.22833936e-07,-1.56641727,1,1,1},
{"objects/intermediates/elements/doorway_portal2.cgf",17.5129,-26.2361,2.4569,1.56649832,1.60451871e-07,-1.57165233,1,1,1},
{"objects/intermediates/elements/doorway_portal2.cgf",12.0591,-4.1231,2.4672,1.56792249,-0.000611373293,0.0609261978,1,1,1},
{"objects/intermediates/elements/doorway_portal2.cgf",17.4866,-12.202,2.4574,1.55951627,-8.27904006e-07,-1.57165234,1,1,1},
{"objects/intermediates/elements/doorway_portal2.cgf",15.7725,-3.9153,2.4698,1.56273921,-0.000611603686,0.0522003818,1,1,1},
{"objects/intermediates/elements/doorway_portal2.cgf",-12.6496,-7.0929,2.5507,1.56300791,2.31680093e-08,0.18767136,1,1,1},
{"objects/intermediates/elements/doorway_portal2.cgf",-5.6791,-5.7915,2.4608,1.56622968,-0.00061219901,0.188587938,1,1,1},
{"objects/intermediates/elements/doorway_portal2.cgf",-2.2592,-5.1583,2.461,1.56300705,-1.25704324e-06,0.17784099,1,1,1},
{"objects/intermediates/elements/doorway_portal2.cgf",17.5063,-29.7701,2.457,1.55951627,-8.27904006e-07,-1.57165234,1,1,1},
{"objects/intermediates/elements/doorway_portal2.cgf",17.4869,-8.6992,2.4944,1.56126229,-8.05959269e-08,-1.57165234,1,1,1},
{"objects/intermediates/elements/doorway_portal2.cgf",4.9194,-4.5554,2.463,1.56756513,-0.000611777543,0.059180382,1,1,1},
{"objects/intermediates/elements/doorway_portal2.cgf",1.3773,-4.756,2.4609,1.56099318,-0.00061251076,0.0591801963,1,1,1},
{"objects/intermediates/elements/doorway_portal2.cgf",8.428,-4.3444,2.4652,1.56099318,-0.00061251076,0.0591801963,1,1,1},
{"objects/intermediates/elements/doorway_portal2.cgf",17.4899,-15.7079,2.4573,1.56126129,1.23834209e-06,-1.56990732,1,1,1},
{"objects/intermediates/elements/doorway_portal2.cgf",17.5124,-22.7099,2.4569,1.56824332,5.92364339e-07,-1.56641532,1,1,1},
{"objects/intermediates/elements/window_portal2.cgf",17.5407,-26.2782,4.4554,1.56138829,-4.00617937e-07,-1.57045632,1,1,1},
{"objects/intermediates/elements/window_portal2.cgf",17.5399,-22.7581,4.4545,1.56138747,0.0220262965,-1.57045592,1,1,1},
{"objects/intermediates/elements/window_portal2.cgf",8.5078,-4.3163,4.4274,1.56238883,0.0220269815,0.0558266591,1,1,1},
{"objects/intermediates/elements/window_portal2.cgf",17.547,-29.8742,4.4104,1.56138829,-4.00617937e-07,-1.57045632,1,1,1},
{"objects/intermediates/elements/window_portal2.cgf",-9.0646,-6.3937,4.4207,1.56238902,-2.59961788e-07,0.182872236,1,1,1},
{"objects/intermediates/elements/window_portal2.cgf",17.5257,-5.3237,4.4555,1.56138829,-4.00617937e-07,-1.57045632,1,1,1},
{"objects/intermediates/elements/window_portal2.cgf",17.5323,-19.2686,4.4105,1.56138829,-4.00617937e-07,-1.57045632,1,1,1},
{"objects/intermediates/elements/window_portal2.cgf",15.8783,-3.8754,4.4729,1.56238985,0.00486811724,0.0558276593,1,1,1},
{"objects/intermediates/elements/window_portal2.cgf",17.5333,-15.7579,4.4561,1.56138902,-0.0171588002,-1.5704556,1,1,1},
{"objects/intermediates/elements/window_portal2.cgf",-12.6013,-7.0477,4.4319,1.56238896,-0.0171588555,0.182871697,1,1,1},
{"objects/intermediates/elements/window_portal2.cgf",12.1211,-4.0967,4.4732,1.56238977,-1.35160031e-07,0.0558267588,1,1,1},
{"objects/intermediates/elements/window_portal2.cgf",-2.2448,-5.1169,4.4647,1.56238868,0.0220268216,0.182870385,1,1,1},
{"objects/intermediates/elements/window_portal2.cgf",1.3632,-4.7154,4.4283,1.56238977,-1.35160031e-07,0.0558267588,1,1,1},
{"objects/intermediates/elements/window_portal2.cgf",4.9982,-4.5118,4.474,1.56238858,-0.0171587309,0.0558273534,1,1,1},
{"objects/intermediates/elements/window_portal2.cgf",17.5288,-12.2699,4.4112,1.56662385,0.00931076011,-1.57045775,1,1,1},
{"objects/intermediates/elements/window_portal2.cgf",-5.6355,-5.7542,4.4657,1.56939278,-4.8003208e-06,0.182872097,1,1,1},
{"objects/intermediates/elements/window_portal2.cgf",17.5277,-8.7688,4.4553,1.56662314,0.00486672384,-1.57045648,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_well.cgf",-3.1081,-8.3884,-2.5726,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_var.cgf",-3.1081,-8.3884,-2.5726,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",27.5646,-30.7021,4.4813,1.55486583,-0.00170851815,1.46815263,1.30014,1.30014,0.95328},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",28.0849,-7.0901,4.4737,1.56973933,7.44734493e-07,1.57031333,1.30014,1.30014,0.74056},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-3.0876,4.9549,4.1214,1.56973987,3.65060056e-07,-2.99351791,1.30014,1.30014,1.07296},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",12.4513,6.9418,4.5122,1.5697409,-3.7732202e-07,-3.02432392,1.30014,1.30014,1.19228},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",28.1373,-11.5996,4.4737,1.56973933,7.44734493e-07,1.57031333,1.30014,1.30014,0.79951},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",25.5474,-35.088,4.4736,1.56974021,-6.68916434e-07,0.831374985,1.30014,1.30014,1.00874},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-12.9185,3.6718,4.1216,1.56973905,-3.38604055e-07,-3.01105432,1.30014,1.30014,0.97581},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",7.2234,6.2766,4.1212,1.56974064,-7.62002385e-07,-3.01702877,1.30014,1.30014,1.18191},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",28.0027,-25.9483,4.4738,1.56974028,4.27209501e-07,1.48256475,1.30015,1.30015,0.96639},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-7.9215,4.3177,4.1213,1.56973996,1.02438765e-06,-3.03786451,1.30014,1.30014,1.01407},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",24.4777,5.1017,4.5121,1.56973978,1.1510609e-06,2.62394632,1.30014,1.30014,1.11082},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",28.2281,-21.0277,4.4738,1.56973932,1.28563236e-06,1.57890535,1.30014,1.30014,0.88622},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",28.0373,-1.1541,4.4737,1.56974031,-8.81496201e-07,1.58049037,1.30014,1.30014,0.70343},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",17.2379,7.4796,4.5121,1.56973973,-4.00133779e-07,-3.03254096,1.30014,1.30014,1.17837},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",28.1788,-16.2231,4.4737,1.56973933,7.44734493e-07,1.57031333,1.30014,1.30014,0.81408},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",2.0242,5.5852,4.1215,1.56973987,3.65060056e-07,-2.99351791,1.30014,1.30014,1.12326},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_c_int_f.cgf",6.1691,0.6924,1.7402,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_c_int_a.cgf",-14.9713,-2.7682,1.7402,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_c_int_g.cgf",10.5649,1.2912,1.7402,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_c_int_l.cgf",23.472,-11.8399,1.7402,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_c_int_j.cgf",23.3413,-3.4579,1.7402,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_c_int_q.cgf",21.7959,-32.319,1.7402,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_c_int_p.cgf",22.8649,-28.3676,1.7402,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_c_int_k.cgf",23.494,-7.8716,1.7402,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_c_int_i.cgf",20.1445,0.814,1.7402,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_c_int_h.cgf",14.7044,1.4146,1.7402,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_c_int_n.cgf",23.305,-20.0765,1.7402,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_proxy_b.cgf",-4.0572,-30.8386,-2.5726,0,0,0,1,1,1},
})
addBuilding("15_italian_court_walls","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_walls_d2.cgf",0,0,0,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_walls_b_2.cgf",-47.0554,42.7784,0,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_walls_c2.cgf",-41.3997,2.4614,0,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_walls_e2.cgf",27.4414,23.2257,0,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_walls_d.cgf",0,0,0,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_walls_c.cgf",-41.3997,2.4614,0,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_walls_e.cgf",27.4414,23.2257,0,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_walls_b.cgf",-47.0554,42.7784,0,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_walls_stairs.cgf",-46.3458,45.9651,2.6696,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_walls_f.cgf",41.0625,36.2561,0,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_shields_gate.cgf",-51.0512,44.5348,6.0608,-0.0181526745,0.00415533526,-1.579348,0.8976,0.8976,0.8976},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/15_court_walls_d_part2.cgf",-0.0001,-0.0001,0,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-i_100.cgf",-51.0348,44.536,2.1417,1.57129534,-5.46130413e-07,-1.58063137,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-i_100.cgf",23.4107,4.9045,2.5944,1.57129548,3.05621938e-07,0.67453182,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_60.cgf",-43.1505,43.0217,3.9202,1.56975247,1.30988166e-07,-0.975519603,1,1,1.18935},
})
addBuilding("barborsky","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/barborsky/barbora_01_church.cgf",0,0,7.4948,0,-0,-2.46091365,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/barborsky/barborsky_02_house.cgf",45.1638,10.8685,1.1476,0,0,-0.855211117,1,1,1},
{"objects/manmade/structures/defensive/walls/unique/kutna_hora/barborsky_wall.cgf",-7.2073,15.8307,6.0046,0,0,-0.820304681,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/barborsky/barborsky_03_house.cgf",62.1606,32.0046,1.1045,0,0,-0.855211117,1,1,1},
{"objects/manmade/structures/defensive/walls/unique/kutna_hora/barborsky_wall_b.cgf",-9.955,-22.6772,6.0046,0,0,-0.820304681,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/barborsky/barborsky_05_house.cgf",13.3784,116.6317,10.4266,0,0,-0.890117989,1,1,1},
{"objects/manmade/structures/defensive/walls/unique/kutna_hora/barborsky_wall_c.cgf",-44.8141,-1.6276,6.0046,0,0,-0.820304681,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/barborsky/barborsky_04_house.cgf",35.6545,105.1713,8.7773,0,0,2.30383359,1,1,1},
{"objects/intermediates/elements/window_church_d.cgf",52.2263,2.6275,4.6154,1.5703193,-9.13227961e-07,0.710936703,0.7729,0.7729,1},
{"objects/intermediates/elements/window_church_d.cgf",57.5862,7.2864,4.5963,1.5703193,-9.13227961e-07,0.710936703,0.7729,0.7729,1},
{"objects/intermediates/elements/window_church_d.cgf",47.4233,-1.5583,4.593,1.5703193,-9.13227961e-07,0.710936703,0.7729,0.7729,1},
{"objects/intermediates/elements/window_church_d.cgf",9.1138,25.0814,12.4965,1.55597216,-1.18498037e-06,2.25040413,1,1,1},
{"objects/intermediates/elements/window_church_barbora.cgf",-7.1497,-14.0449,15.7161,1.57079768,4.1379007e-07,-0.593876323,1,1,1},
{"objects/intermediates/elements/window_church_barbora.cgf",13.4657,-10.4905,15.7161,1.57079823,6.29853876e-07,0.930036913,1,1,1},
{"objects/intermediates/elements/window_church_barbora.cgf",12.0419,10.8982,15.7161,1.57079757,6.6653597e-07,2.16003685,1,1,1},
{"objects/intermediates/elements/window_church_barbora.cgf",16.3245,-3.5139,15.7161,1.57079739,-9.27346585e-07,1.43030577,1,1,1},
{"objects/intermediates/elements/window_church_barbora.cgf",0.0737,-16.5693,15.7161,1.57079774,5.33179337e-08,-0.0754208663,1,1,1},
{"objects/intermediates/elements/window_church_barbora.cgf",-13.018,-9.3299,15.7161,1.57079763,5.57549578e-07,-0.810497199,1,1,1},
{"objects/intermediates/elements/window_church_barbora.cgf",15.4766,4.0587,15.7161,1.57079749,8.03307249e-07,1.93338615,1,1,1},
{"objects/intermediates/elements/window_church_barbora.cgf",7.5271,-15.2586,15.7161,1.57079801,1.08059471e-06,0.429215861,1,1,1},
{"objects/intermediates/elements/window_church_c.cgf",12.8279,20.3842,16.2998,1.56493197,5.32874346e-07,2.24856065,1,1,1},
{"objects/intermediates/elements/window_church_c.cgf",-22.4641,-8.1948,16.2998,1.56493289,7.93808526e-07,-0.886680374,1,1,1},
{"objects/intermediates/elements/window_church_g.cgf",52.0978,2.7195,10.3748,1.57079633,0,0.719348832,1,1,1},
{"objects/intermediates/elements/window_church_g.cgf",53.3415,17.9331,10.3748,1.57079633,0,2.29014572,1,1,1},
{"objects/intermediates/elements/window_church_g.cgf",48.3375,23.6895,10.3748,1.57079633,0,2.29014572,1,1,1},
{"objects/intermediates/elements/window_church_g.cgf",47.3015,-1.4498,10.3748,1.57079633,0,0.719348832,1,1,1},
{"objects/intermediates/elements/window_church_g.cgf",57.4652,7.3853,10.3748,1.57079633,0,0.719348832,1,1,1},
{"objects/intermediates/elements/window_church_g.cgf",43.3501,23.6544,10.3748,1.57079633,0,-2.42224117,1,1,1},
{"objects/intermediates/elements/window_church_g.cgf",37.0128,3.7602,10.3748,1.57079633,0,-0.851446936,1,1,1},
{"objects/intermediates/elements/window_church_g.cgf",33.1363,14.7757,10.3748,1.57079633,0,-2.42224117,1,1,1},
{"objects/intermediates/elements/window_church_g.cgf",58.3003,12.2287,10.3748,1.57079633,0,2.29014572,1,1,1},
{"objects/intermediates/elements/window_church_g.cgf",42.0234,-2.0039,10.3748,1.57079633,0,-0.851446936,1,1,1},
{"objects/intermediates/elements/window_church_h.cgf",11.2262,14.8104,16.022,1.56167682,-2.20195754e-07,0.676506849,0.85692,0.83338,1},
{"objects/intermediates/elements/window_church_h.cgf",-16.5539,-7.6855,16.022,1.56167682,-2.20195754e-07,0.676506849,0.85692,0.83338,1},
{"objects/manmade/common_fixtures/doors/gate_a_doors.cgf",37.6896,106.6871,8.3616,0,0,2.30383359,1.34,1.34,1.34},
{"objects/manmade/common_fixtures/doors/gate_a_doors.cgf",57.1449,35.3055,4.3769,0,0,-2.42600824,1.24,1.24,1.24},
{"objects/manmade/common_fixtures/doors/gate_a_doors.cgf",38.0329,19.0844,3.5288,0,0,-2.42600824,1.6214,1.6214,1.6214},
{"objects/manmade/common_fixtures/doors/gate_a_doors.cgf",37.0235,3.7077,3.8315,0,0,-0.855211117,1.21,1.21,1.21},
{"objects/manmade/common_fixtures/doors/gate_a_doors.cgf",38.0329,19.0844,7.501,0,0,-2.42600824,1.6214,1.6214,1.6214},
{"objects/manmade/common_fixtures/doors/gate_a_doors.cgf",31.3863,10.1925,7.501,0,0,-0.855211117,1.6214,1.6214,1.6214},
{"objects/intermediates/elements/window_church_f.cgf",9.1069,25.0925,18.1838,1.55597216,-1.18498037e-06,2.25040413,1,1,1},
{"objects/intermediates/elements/window_church_f.cgf",5.274,29.6986,18.1838,1.56798516,-1.28803964e-07,2.25335471,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",-23.1122,-6.8299,6.8253,0,-0,-0.890117989,1.7227,1.7227,1.7227},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",13.4395,19.1564,6.8253,0,0,2.25147466,1.7227,1.7227,1.7227},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",-1.7536,22.7203,6.8253,0,-0,-0.890117989,1.7227,1.7227,1.7227},
{"objects/intermediates/elements/doorway_townhouse-i_100.cgf",34.3538,103.6809,8.3635,1.57087099,-8.13290991e-07,-0.83774127,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-i_100.cgf",37.8937,106.8682,8.3635,1.57087042,4.78613682e-07,2.30385268,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-g_60.cgf",57.3113,35.8515,6.131,1.59255039,3.0727036e-07,-2.42491654,1,1,1},
{"objects/intermediates/elements/banner_metal_a.cgf",45.251,10.8884,51.1821,0,0,0,1.85,1.85,1.85},
{"objects/intermediates/elements/doorway_blocks_c.cgf",44.1655,-6.9796,1.2592,1.50049148,4.94203831e-07,1.17668888,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",40.1381,22.5416,8.6438,1.57079504,-5.87246207e-07,2.2851669,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",34.4596,4.9742,6.4933,1.57079583,-1.32495464e-06,0.714369293,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",33.4969,5.9612,6.4933,1.57079583,-1.32495464e-06,-2.42722336,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",39.1566,21.5808,8.6414,1.57079504,-5.87246207e-07,-0.85642575,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",35.3727,18.4017,8.6403,1.57079504,-5.87246207e-07,2.2851669,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",34.3925,17.4395,8.6414,1.57079504,-5.87246207e-07,-0.85642575,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",63.3935,41.1452,6.9902,1.53859708,9.27432561e-07,-2.42456948,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",60.7311,38.8309,6.9902,1.53859708,9.27432561e-07,-2.42456948,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",63.7355,26.1432,2.6648,1.56686983,-6.58731471e-07,0.71653133,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",60.6648,23.4739,2.6648,1.56686983,-6.58731471e-07,0.71653133,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-2.6896,28.9929,19.7101,1.57066892,-1.727921e-07,3.05004973,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-2.6872,29.0188,14.7439,1.55173007,-0.000184482546,3.04033411,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-2.6833,29.061,12.3001,1.54685964,-0.00016577424,3.04133855,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-2.6888,29.0015,17.2334,1.57066892,-1.727921e-07,3.05004973,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",61.9436,24.0866,6.6953,1.57079633,0,0.713483751,1.07088,1.3902,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",56.5981,23.0262,6.6953,1.57079504,-5.87815954e-07,-0.857311752,1.07088,1.3902,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",71.4514,32.3166,6.6953,1.57079633,0,0.713483751,1.07088,1.3902,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",68.4936,29.7563,6.6953,1.57079633,0,0.713483751,1.07088,1.3902,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",62.0785,26.6169,11.5437,1.570795,4.94372118e-07,0.714232405,0.75948,0.75288,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",61.8608,37.6094,11.5437,1.570795,4.94372118e-07,-2.42736025,0.75948,0.75288,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",56.5547,32.9882,11.5437,1.570795,4.94372118e-07,-2.42736025,0.75948,0.75288,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",67.3846,31.2382,11.5437,1.570795,4.94372118e-07,0.714232405,0.75948,0.75288,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",65.7199,26.8352,6.6858,1.57097472,1.04232058e-07,2.25567564,1.09543,1.54115,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",66.8849,27.7591,6.6855,1.57097406,-7.95338861e-07,2.24459892,1.09543,1.54115,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",66.7553,26.5534,6.6856,1.57097346,-1.42720021e-08,0.684060799,1.09543,1.54115,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",67.063,27.1317,6.6856,1.57097366,-1.11185449e-06,1.4592014,1.09543,1.54115,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",66.117,26.3629,6.6857,1.5709733,9.68330089e-07,-0.106869233,1.09543,1.54115,1},
})
addBuilding("ceska_10","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/ceska/ceska_10_house.cgf",0,0,5.1136,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/ceska/ceska_10_house_wall.cgf",-5.7879,14.2254,2.4225,0,0,0,1,1,1},
{"objects/intermediates/elements/chimney_b.cgf",-2.6656,-0.0971,9.5658,0,-0,1.9198612,1,1,0.90947},
{"objects/manmade/common_fixtures/doors/gate_b_doors_v2.cgf",3.9764,-9.3039,1.1292,-0.0298642847,8.25440457e-07,0.301769305,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_v2.cgf",-4.9148,8.4111,1.4313,-0.0272114455,0.00768579057,-2.8295848,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors.cgf",3.4232,1.9888,1.0391,-0.0431065815,-1.18916149e-07,1.87745146,0.93998,0.93998,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors.cgf",-5.6074,16.0962,-0.01,-0.00176999374,1.04505937e-06,-1.38077258,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_a_doors.cgf",-12.1062,19.887,0.2369,0,0,-2.65290039,1.0692,1.0692,1.0692},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",-2.2461,9.4723,9.1434,1.56865386,6.31555655e-07,-2.84152596,0.73347,0.97429,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",-3.3731,9.1281,7.1127,1.56865386,6.31555655e-07,-2.84152596,0.73347,0.97429,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",-6.0112,8.3119,7.1127,1.56865386,6.31555655e-07,-2.84152596,0.73347,0.97429,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",-0.7487,9.9402,7.1127,1.56865386,6.31555655e-07,-2.84152596,0.73347,0.97429,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",-4.4618,8.7868,9.1434,1.56865386,6.31555655e-07,-2.84152596,0.73347,0.97429,1},
{"objects/intermediates/elements/doorway_townhouse-h_100.cgf",4.1063,2.2052,2.4723,1.5276903,-5.76200443e-08,1.87745051,0.93998,0.93998,1},
{"objects/intermediates/elements/doorway_townhouse-h_60.cgf",-12.2248,20.1056,1.4377,1.5675666,6.17720149e-07,-2.63850871,0.80286,0.80286,0.56804},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",-5.5706,8.4966,2.5804,1.543584,0.00768636644,-2.82958355,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",3.4553,-9.7688,2.3486,1.54093281,-2.64600076e-08,0.301768358,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",-5.8208,15.6317,1.1862,1.56902633,-8.47360788e-08,-1.3807744,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-7.149,4.0223,2.8631,1.55447997,2.992316e-07,-1.25950588,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",5.5919,-2.5702,2.8631,1.55448059,-4.62203748e-07,1.84891699,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",0.3529,-10.1977,2.5322,1.53277905,-6.96436249e-07,-0.0507848938,1,1,1},
{"objects/intermediates/elements/window_plaster_b.cgf",5.2669,-9.1178,6.0777,1.57258784,-6.77181964e-07,0.306654815,1,1,1},
{"objects/intermediates/elements/window_plaster_b.cgf",3.7642,2.9799,6.074,1.57258939,1.53188003e-07,1.87745057,1,1,1},
{"objects/intermediates/elements/window_plaster_b.cgf",2.7704,-9.8878,6.0778,1.57258784,-6.77181964e-07,0.306654815,1,1,1},
{"objects/intermediates/elements/window_plaster_b.cgf",5.3515,-2.0329,6.074,1.57258939,1.53188003e-07,1.87745057,1,1,1},
{"objects/intermediates/elements/window_plaster_b.cgf",6.3741,-5.2624,6.074,1.57258939,1.53188003e-07,1.87745057,1,1,1},
{"objects/intermediates/elements/window_plaster_b.cgf",-4.5091,-4.0679,6.0912,1.57258948,3.78534216e-07,-1.25650718,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-5.3188,3.1625,9.9006,1.57079633,0,-1.1914193,0.73845,0.71943,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-2.3327,-3.7591,10.0895,1.57079633,0,-1.24230144,0.73845,0.71943,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-1.2474,-10.0302,5.4446,1.570195,1.82520109e-07,-0.0605503388,1.35423,1.35423,1},
})
addBuilding("chmelna_06_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/chmelna/chmelna_06_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-5.805,7.968,6.3469,1.54602771,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-2.933,11.8234,5.648,1.54616436,-1.39335863e-07,3.14158134,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-5.7578,7.2232,10.234,1.56633432,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-2.933,1.7557,9.9299,1.56643206,0,0,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-2.933,11.762,9.9299,1.57014296,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-2.933,1.6936,5.648,1.53017732,5.74399925e-08,2.82784363e-06,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-5.7911,4.3905,6.5538,1.54602771,0,-1.57079633,1,1,1},
})
addBuilding("chmelna_07_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/chmelna/chmelna_07_house.cgf",0,0,0.0443,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a.cgf",-0.114,4.1,1.1203,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_blocks_a-frame_60.cgf",-7.221,-4.1,1.7097,1.57079633,-0,0,1,1,1},
{"objects/intermediates/elements/window_blocks_a-frame_60.cgf",7.6003,-4.1,1.7097,1.57079633,-0,0,1,1,1},
{"objects/intermediates/elements/window_blocks_a-frame_60.cgf",9.85,-1.6348,1.7097,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_blocks_a-frame_60.cgf",-4.4442,-4.1,1.7097,1.57079633,-0,0,1,1,1},
{"objects/intermediates/elements/window_castle_f_100.cgf",7.3182,4.1,1.8784,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",0.5149,-4,5.1352,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-3.9331,-4,5.1352,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-7.3475,-4,5.5302,1.57079633,0,0,0.84,0.84,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",9.75,-0.0323,5.5302,1.57079633,0,1.57079633,0.84,0.84,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",4.5138,-4,5.5302,1.57079633,0,0,0.84,0.84,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",9.75,2.0526,5.5302,1.57079633,0,1.57079633,0.84,0.84,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",9.75,-2.1172,5.5302,1.57079633,0,1.57079633,0.84,0.84,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",7.5175,-4,5.5302,1.57079633,0,0,0.84,0.84,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.1686,4,5.5302,1.57079633,0,-3.14159265,0.84,0.84,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-6.0696,4,5.5302,1.57079633,0,-3.14159265,0.84,0.84,1},
})
addBuilding("chmelna_12_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/chmelna/chmelna_12_house.cgf",0,0,0.13,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_stones_a.cgf",-1.7835,-10.6745,1.6953,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_stones_a.cgf",4.2099,3.1948,2.7708,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_stones_a.cgf",5.4963,-2.4811,1.1222,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_stones_b.cgf",-4.5037,-5.6739,3.5803,1.57079633,0,-1.57079633,0.60961,0.60961,1},
{"objects/intermediates/elements/window_stones_b.cgf",2.4987,-10.6745,1.8095,1.57079633,0,0,0.6127,0.6127,1},
{"objects/intermediates/elements/window_stones_b.cgf",-4.5037,-1.0711,3.5803,1.57079633,0,-1.57079633,0.63212,0.63212,1},
{"objects/intermediates/elements/doorway_townhouse-h_60.cgf",5.4963,6.6921,3.2916,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-h_60.cgf",-4.5037,7.1107,3.2773,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/climbthrough-window_60_a.cgf",5.4963,-6.8768,1.0219,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-1.1037,-4.901,6.2194,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-1.1037,-2.6255,6.2194,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-3.0952,-6.6745,6.1981,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",0.3713,-7.9274,6.1893,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",2.0875,-10.9065,9.6744,1.57079633,0,0,1,1.34059,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-1.1811,-10.9065,9.6809,1.57079633,0,0,1,1.36017,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",2.0841,-10.6745,6.55,1.57079633,0,0,0.93503,1,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-1.1403,-10.6745,6.55,1.57079633,0,0,0.93503,1,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-4.5037,-2.1922,6.3825,1.57079633,0,-1.57079633,0.93675,1,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",5.4963,-5.2871,6.5272,1.57079633,0,1.57079633,0.85141,1.09552,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",5.4963,-2.1079,6.5196,1.57079633,0,1.57079633,0.85141,1.07168,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-4.5037,-8.5483,6.3825,1.57079633,0,-1.57079633,0.88951,1,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",5.4963,1.1426,6.4962,1.57079633,0,1.57079633,0.88638,1.03739,1},
})
addBuilding("fisher_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/vidlak/fisher_house.cgf",0,0,0,0,0,-0.706858472,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",0.9968,0.1613,0.0967,1.57079633,0,2.43406737,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-1.0232,-5.4611,0.2133,1.57079761,-5.92073636e-07,0.863937262,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",1.4641,-2.5489,0.2133,1.57079761,-5.92073636e-07,0.863937262,1,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",2.9154,5.6754,1.5765,1.57079633,0,2.43416403,1,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",4.5434,4.2867,1.5765,1.57079633,0,2.43473311,1,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",4.9454,1.5272,1.4634,1.57079633,0,0.863937854,1,1,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",-6.6348,-1.872,1.7219,1.5707982,6.9311237e-07,-2.27859067,1,1,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",-3.2836,2.0518,1.7219,1.5707982,6.9311237e-07,-2.27859067,1,1,1},
})
addBuilding("herbalist_kop","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kopanina/herbalist_kop.cgf",0,0,0.0626,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_a2.cgf",-1.35,-6.3377,0.0223,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_a2.cgf",0.3851,-3.047,0.0606,1.55972864,-5.50133911e-07,-0.000354969968,1,1,1},
{"objects/intermediates/elements/doorway_timber_a.cgf",-1.4639,1.1296,0.0807,1.57079774,0,-0,1,1,1},
{"objects/intermediates/elements/window_timber_b.cgf",0.1403,3.6862,1.541,1.57079491,3.80000302e-11,-3.14153891,1.10992,1.10992,1},
{"objects/intermediates/elements/window_timber_b.cgf",-1.0952,-3.0377,1.4675,1.57087552,-1.34399917e-09,3.39411149e-05,1.10602,1.10602,1},
})
addBuilding("house_1s_2r_a","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_1s_2r_a.cgf",0,0,0.0641,0,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_g.cgf",1.3494,6.969,1.3271,1.57079633,-0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_g.cgf",-0.9161,6.9659,1.3284,1.57079633,-0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_g.cgf",3.1512,2.2807,1.223,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-g.cgf",3.1541,-0.6531,1.1829,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-g.cgf",-0.1691,-2.7769,1.2749,1.57079633,0,3.14159265,1,1.01613,1},
})
addBuilding("house_1s_2r_b","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_1s_2r_b.cgf",0,0,0.035,0,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",-0.022,6.0271,1.6184,-1.57079633,-0.00464993753,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",-1.4255,-5.9952,1.3925,-1.57079633,0.0030320749,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",1.4118,-5.9952,1.4123,-1.57079633,-0.001268549,3.14159124,1,1,1},
{"objects/intermediates/elements/doorway_timber_a2.cgf",3,3.2636,0.1423,1.57079633,-0.00411600242,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_a2.cgf",1.2133,0.5768,0.0252,1.57079633,0.00302641806,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",3,-2.7279,1.9807,1.57079633,-0.0108140568,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",-1.7266,0.5769,2.5677,-1.57079633,0.00537967658,0,1.4,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",-3,2.6922,1.9247,-1.57079633,0.00130799981,1.57079633,1,1,1},
})
addBuilding("house_1s_3r_b","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_1s_3r_b.cgf",0,0,0.038,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/door_attic_house_1s_4r_b_static.cgf",2.9492,-14.3533,3.2592,0,-0,-2.61799406,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d_half-white.cgf",2.4907,-2.0473,0.7534,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d_half-white.cgf",5.456,-4.7937,0.7395,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d_half-white.cgf",0.8056,-7.8778,0.7534,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",5.6936,-10.9519,1.3778,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",3.5018,8.6656,1.4698,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",5.6936,1.5226,1.3964,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",-0.0228,8.6656,1.4698,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",5.6936,5.2169,1.3964,1.57079633,0,1.57079633,1,1,1},
})
addBuilding("house_1s_3r_c","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_1s_3r_c.cgf",0,0,0.0874,0,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",3.7635,4.0331,1.5251,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",3.7635,6.2026,1.5251,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",1.415,7.8971,1.5077,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",-1.628,7.8971,1.5148,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",3.7858,-5.0055,1.5585,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-half-white.cgf",0.4942,-2.0849,0.0307,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-half-white.cgf",3.5116,0.0295,0.0371,1.57079633,0,-1.55807224,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-half-white.cgf",0.559,2.0047,0.0223,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-half-white.cgf",3.5465,0.0498,0.049,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_small-half-white.cgf",-3.7688,-0.0089,1.9385,1.57313633,2.64420163e-07,-1.57102233,1,1,1},
{"objects/intermediates/elements/window_timber_a_small-white.cgf",-0.0674,7.8971,2.5507,1.57079633,0,3.14159265,1,1,1},
})
addBuilding("house_1s_3r_c_mirrored","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_1s_3r_c_mirrored.cgf",0,0,0.0874,0,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",-3.7635,6.2026,1.5251,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",-3.7858,-5.0055,1.5585,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",-3.7635,4.0331,1.5251,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",-1.415,7.8971,1.5077,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",1.628,7.8971,1.5148,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-half-white.cgf",-3.5116,0.0295,0.0371,1.57079633,0,1.55807224,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-half-white.cgf",-0.4942,-2.0849,0.0307,1.57079633,0,-3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-half-white.cgf",-0.559,2.0047,0.0223,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_small-half-white.cgf",3.7688,-0.0089,1.9385,1.57313633,-2.64420163e-07,1.57102233,1,1,1},
{"objects/intermediates/elements/window_timber_a_small-white.cgf",0.0674,7.8971,2.5507,1.57079633,0,3.14159265,1,1,1},
})
addBuilding("house_1s_3r_d","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_1s_3r_d.cgf",0,0,0.086,0,0,0,1,1,1},
{"objects/manmade/structures/logistical/fences/fence_sticks_c_gate.cgf",3.4348,-4.7595,0.0491,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-half-plaster.cgf",3.7176,0.9361,0.0705,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-half-plaster.cgf",0.4913,3.1889,0.0705,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-half-plaster.cgf",3.7176,-4.1209,0.0705,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-half-plaster.cgf",-3.7896,1.4273,2.1788,1.57079633,0,-1.57079633,0.64257,1,1},
{"objects/intermediates/elements/window_timber_a_big-half-plaster.cgf",-1.4174,-7.0613,1.5731,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",0.526,-1.1869,0.0705,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",3.7176,7.0798,1.5731,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",-3.7896,6.7926,1.5731,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",-1.4288,8.6534,1.5731,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",1.8867,8.6534,1.5731,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",3.7176,4.5047,1.5731,1.57079633,0,1.57079633,1,1,1},
})
addBuilding("house_1s_3r_e","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_1s_3r_e.cgf",0,0,0.0163,0,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-half-white.cgf",-3.0035,-3.2332,1.3667,-1.57079633,0.00693601381,1.57079633,0.84379,0.98107,1},
{"objects/intermediates/elements/window_timber_a_big-half-white.cgf",-3.0035,-5.7813,1.3608,-1.57079633,-0.00973203997,1.57079633,0.83296,0.96848,1},
{"objects/intermediates/elements/window_timber_a_big-half-white.cgf",1.1206,-7.6089,1.4938,-1.57079633,0.00137461494,3.14159265,0.81702,1.04506,1},
{"objects/intermediates/elements/window_timber_a_big-half-white.cgf",-1.1785,-7.6089,1.4843,-1.57079633,0.00133501699,3.14159265,0.81702,1.04506,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",-3.008,0.0257,1.3582,1.57079633,0,-1.57273633,0.73911,1,1},
{"objects/intermediates/elements/doorway_timber_a2.cgf",-3.0035,1.9092,0.1054,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_a2.cgf",-1.3747,3.0199,0.0265,1.57079774,0.00218920259,1.54800309e-09,1,1,1},
{"objects/intermediates/elements/doorway_timber_a2.cgf",1.4437,3.0199,0.0265,1.57079774,0.00218920259,1.54800309e-09,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-half-white.cgf",-1.2196,-1.116,0.0256,1.57079633,-0.00344502464,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",-1.4751,7.1412,2.0143,-1.57717848,0.00750528794,-3.14114991,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",2.7426,1.0455,2.1061,-1.57717872,0.00750547186,1.57124038,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",0.0349,-7.6089,2.9907,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",1.4638,7.1412,2.0143,-1.57717848,0.00750528794,-3.14114991,1,1,1},
})
addBuilding("house_1s_3r_f","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_1s_3r_f.cgf",0,0,0,0,0,0,1,1,1},
{"objects/manmade/structures/industrial/hay/hay_pile_a.cgf",2.5311,1.3439,3.1275,0,-0,-2.14675445,1,1,1},
{"objects/manmade/structures/industrial/hay/hay_pile_a.cgf",-1.7539,0.1813,3.1275,0,0,0,1,1,1},
{"objects/manmade/structures/industrial/hay/hay_pile_a.cgf",-2.5453,-1.358,3.1275,0,-0,-2.14675445,1,1,1},
{"objects/manmade/structures/industrial/hay/hay_pile_b.cgf",-0.7449,0.8434,3.0264,0,-0,-2.14675445,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",3.3725,0.066,0.1321,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-0.0845,2.3784,0.135,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-0.0845,-1.9747,0.116,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",1.4497,7.7473,1.6019,1.57079633,0,-3.14159265,0.90263,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",3.6243,4.7491,1.7593,1.57079633,0,1.57079633,0.90263,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",-1.6289,7.7473,1.6019,1.57079633,0,-3.14159265,0.90263,1,1},
{"objects/manmade/common_fixtures/windows/window_shutter_rustic_slide_a_left.cgf",-1.9178,7.5196,1.5878,0,0,0,1,1,1},
{"objects/manmade/common_fixtures/windows/window_shutter_rustic_slide_a_right.cgf",1.7349,7.5196,1.5878,0,0,0,1,1,1},
{"objects/manmade/common_fixtures/windows/window_shutter_rustic_slide_a_right.cgf",3.3621,4.5291,1.7347,9.78746895e-07,-0.0174536855,-1.58824862,1,1,1},
{"objects/manmade/common_furniture/sacks/sack_a.cgf",1.5811,0.9944,3.1924,0.352058854,-0.488133682,-1.55460959,1,1,1},
{"objects/manmade/common_furniture/sacks/sack_a.cgf",-1.7302,1.5744,3.1924,-0,0,-1.46607692,1,1,1},
{"objects/manmade/common_furniture/sacks/sack_a.cgf",0.8293,1.3553,3.1664,1.62652354e-08,0.122172973,1.22173132,1,1,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",-0.1581,7.7414,2.6011,1.57079633,0,3.14159265,0.49978,1,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",-3.877,0.1632,1.8579,1.57079633,0,-1.57079633,0.55752,1,1},
{"objects/manmade/structures/industrial/hay/hay_small_pile_a.cgf",-0.6178,-1.4044,3.2358,0,0,-0.837756425,1.4913,1.4913,1.4913},
{"objects/manmade/structures/industrial/hay/hay_small_pile_c.cgf",1.4919,0.3529,3.1736,0,0,-0.837759065,1.6,1.6,1.6},
{"objects/manmade/structures/industrial/hay/hay_small_pile_c.cgf",0.2627,-0.8123,3.1924,0,0,-0.837759065,1.6,1.6,1.6},
{"objects/manmade/structures/industrial/hay/decal_straw_a.cgf",-1.5638,-3.3819,3.1924,0,0,-0.890117989,1,1,1},
{"objects/manmade/structures/industrial/hay/decal_straw_a.cgf",2.6832,-1.4957,3.1924,0,-0,-2.61799406,1,1,1},
{"objects/manmade/structures/industrial/hay/decal_straw_a.cgf",2.5262,-4.9904,3.1924,0,0,-0.890117989,1,1,1},
{"objects/manmade/structures/industrial/hay/decal_straw_a.cgf",0.087,-1.8795,3.1924,0,0,-0.890117989,1,1,1},
{"objects/manmade/structures/industrial/hay/decal_straw_a.cgf",1.8709,-0.2543,3.1924,0,0,-1.97222223,1,1,1},
{"objects/manmade/structures/industrial/hay/decal_straw_a.cgf",0.225,-4.6128,3.1924,0,0,0,1,1,1},
})
addBuilding("house_1s_3r_f_mirrored","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_1s_3r_f_mirrored.cgf",0,0,0,0,0,0,1,1,1},
{"objects/manmade/structures/industrial/hay/hay_pile_a.cgf",2.5413,0.0137,3.1924,0,0,-1.06465038,0.78,0.78,0.78},
{"objects/manmade/structures/industrial/hay/hay_pile_a.cgf",1.4682,-1.2764,3.1658,0,0,0,1,1,1},
{"objects/manmade/structures/industrial/hay/hay_pile_a.cgf",-1.0038,-2.0541,3.1924,0,0,-1.06465038,0.78,0.78,0.78},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-0.0845,-3.7265,0.1352,1.57079633,0,3.14158983,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",3.3725,-1.6368,0.1321,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-0.0845,0.6299,0.1969,1.57079633,0,3.14158983,1,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",3.6243,-6.3512,1.7593,1.57079633,0,1.57079633,0.90263,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",1.4498,-9.0968,1.6,1.57079633,0,-3.14159265,0.90263,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",-1.6289,-9.0962,1.6019,1.57079633,0,-3.14159265,0.90263,1,1},
{"objects/manmade/common_furniture/sacks/sack_a.cgf",-1.6608,-2.7436,3.1924,-0.228302445,0.494258308,-1.86406846,1,1,1},
{"objects/manmade/common_furniture/sacks/sack_a.cgf",0.4203,-3.0208,3.1924,-3.56579799e-07,0.122173708,-1.53589033,1,1,1},
{"objects/manmade/common_furniture/sacks/sack_a.cgf",1.2333,-2.9301,3.1924,0.000363862026,0.394360121,-2.74956112,1,1,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",-0.1581,-9.0908,2.6011,1.57079633,0,3.14158983,0.49978,1,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",-3.877,-1.762,1.8579,1.57079633,0,-1.57079633,0.55752,1,1},
{"objects/manmade/structures/industrial/hay/hay_small_pile_b.cgf",0.9155,0.4584,3.1924,0,0,-1.06465038,1.2402,1.2402,1.2402},
{"objects/manmade/structures/industrial/hay/hay_small_pile_b.cgf",2.4656,1.2881,3.1924,0,0,-1.06465038,1.59986,1.59986,1.59986},
{"objects/manmade/structures/industrial/hay/decal_straw_a.cgf",-1.0151,2.1284,3.1924,0,-0,-2.60054107,0.74114,0.74114,0.74114},
{"objects/manmade/structures/industrial/hay/decal_straw_a.cgf",1.6047,2.0512,3.1924,0,0,-1.06465038,0.90535,0.90535,0.90535},
{"objects/manmade/structures/industrial/hay/decal_straw_a.cgf",0.9629,1.1598,3.1924,0,0,1.76278341,0.90535,0.90535,0.90535},
{"objects/manmade/structures/industrial/hay/decal_straw_a.cgf",1.1274,4.5767,3.1924,0,0,1.76278341,0.90535,0.90535,0.90535},
{"objects/manmade/structures/industrial/hay/decal_straw_a.cgf",-2.2679,-0.9325,3.1924,0,0,2.37364714,1.02937,1.02937,1.02937},
{"objects/manmade/structures/industrial/hay/decal_straw_a.cgf",-0.3332,-0.0358,3.1924,0,-0,-2.26892868,1.02937,1.02937,1.02937},
})
addBuilding("house_1s_3r_g","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_1s_3r_g.cgf",0,0,0.0928,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-pasparta.cgf",3.2632,-0.1648,0.0773,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-pasparta.cgf",-3.284,0.0286,0.0705,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-pasparta.cgf",1.3643,-9.7622,1.7263,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-pasparta.cgf",3.2632,-6.649,1.7132,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-pasparta.cgf",-1.3501,-9.7622,1.7263,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-pasparta.cgf",-3.284,-6.5608,1.742,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-1.6171,-2.1378,0.0521,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-1.5841,1.988,0.0571,1.57079633,0,0,1,1,1},
})
addBuilding("house_1s_3r_h","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_1s_3r_h.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-0.0845,-1.9747,0.116,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-0.0845,2.3784,0.135,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",3.3725,0.066,0.1321,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",3.6243,4.7485,1.7468,1.57079633,0,1.57079633,0.90263,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",-1.6289,7.7473,1.6019,1.57079633,0,-3.14159265,0.90263,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",1.4497,7.7473,1.6019,1.57079633,0,-3.14159265,0.90263,1,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",-3.877,0.1632,1.8579,1.57079633,0,-1.57079633,0.55752,1,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",-0.1581,7.7414,2.6011,1.57079633,0,3.14159265,0.49978,1,1},
})
addBuilding("house_1s_4r_a","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_1s_4r_a.cgf",0,0,0.0163,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_1s_4r_a_base.cgf",0,0,0.0163,0,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-half-white.cgf",-3.0035,-5.7813,1.5534,-1.57079633,-0.00973203997,1.57079633,0.83296,0.96848,1},
{"objects/intermediates/elements/window_timber_a_big-half-white.cgf",-3.0035,-3.2332,1.5622,-1.57079633,0.00693601381,1.57079633,0.84379,0.98107,1},
{"objects/intermediates/elements/window_timber_a_big-half-white.cgf",-1.1785,-7.6089,1.4843,-1.57079633,0.00133501699,3.14159265,0.81702,1.04506,1},
{"objects/intermediates/elements/window_timber_a_big-half-white.cgf",1.1206,-7.6089,1.4938,-1.57079633,0.00137461494,3.14159265,0.81702,1.04506,1},
{"objects/intermediates/elements/doorway_timber_a2.cgf",1.4437,3.0199,0.0265,1.57079774,0.00218920259,1.54800309e-09,1,1,1},
{"objects/intermediates/elements/doorway_timber_a2.cgf",-3.0035,0.9169,0.1054,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_a2.cgf",-1.3747,3.0199,0.0265,1.57079774,0.00218920259,1.54800309e-09,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-half-white.cgf",-1.2196,-1.116,0.0256,1.57079633,-0.00344502464,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",-3.0019,5.8277,2.0737,-1.57717872,0.00750547186,1.57124038,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",2.7426,5.8277,2.0747,-1.57717872,0.00750547186,1.57124038,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",0.0192,-7.6087,3.726,-1.57717848,0.00750528794,-3.14114991,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",2.7426,1.0455,2.0747,-1.57717872,0.00750547186,1.57124038,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",0.0192,-1.369,3.6712,-1.57717848,0.00750528794,-3.14114991,1,1,1},
})
addBuilding("house_1s_4r_a_mirror","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_1s_4r_a_mirror.cgf",0,0,0.0163,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_1s_4r_a_mirror_base.cgf",-0.0426,0.0021,0.1014,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_1s_4r_a_mirror_cellar.cgf",0,0,0.0163,0,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-half-white.cgf",3.0194,-3.2673,1.5536,-1.57079633,-0.00973203997,-1.57079633,0.83296,0.96848,1},
{"objects/intermediates/elements/window_timber_a_big-half-white.cgf",-1.1993,-7.6279,1.4843,-1.57079633,0.00133501699,3.14159265,0.81702,1.04506,1},
{"objects/intermediates/elements/window_timber_a_big-half-white.cgf",3.0194,-5.8156,1.5621,-1.57079633,0.00693601381,-1.57079633,0.84379,0.98107,1},
{"objects/intermediates/elements/window_timber_a_big-half-white.cgf",1.0998,-7.6279,1.4938,-1.57079633,0.00137461494,3.14159265,0.81702,1.04506,1},
{"objects/intermediates/elements/doorway_timber_a2.cgf",3.0063,0.9271,0.1054,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_a2.cgf",1.4437,3.0207,0.0265,1.57079774,-0.00218920259,-1.54800309e-09,1,1,1},
{"objects/intermediates/elements/doorway_timber_a2.cgf",-1.3747,3.0182,0.0265,1.57079774,-0.00218920259,-1.54800309e-09,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-half-white.cgf",1.2337,-1.1065,0.0256,1.57079633,0.00344502464,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",0.0192,-1.3685,3.6712,-1.57717848,-0.00750528794,3.14114991,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",-2.9971,5.8227,2.0737,-1.57717772,-0.00750446472,1.57035327,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",-2.7399,1.0128,2.0747,-1.56441393,0.00750346551,-1.57123839,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",0.0192,-7.6097,3.726,-1.56441417,0.00750528794,3.14114991,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",2.7426,5.8493,2.0747,-1.57717772,-0.00750446472,1.57035327,1,1,1},
})
addBuilding("house_1s_4r_angled_a","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_1s_4r_angled_a.cgf",0,0,0.0473,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-half-plaster.cgf",3.2248,-0.5231,0.1637,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-half-plaster.cgf",7.1611,1.6062,0.1637,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-half-plaster.cgf",-0.7204,-2.9546,0.0705,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-half-plaster.cgf",-2.8396,-0.5108,1.6008,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",2.9748,-6.6884,1.6008,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",-2.5896,-7.2668,1.6008,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",-2.5906,-4.7375,1.6008,1.57079633,0,1.57012833,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",-0.6397,-8.65,1.6008,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",1.4166,-8.6508,1.6008,1.57079633,0,-3.14063382,1,1,1},
{"objects/intermediates/elements/doorway_timber_a2.cgf",1.4735,1.605,0.0728,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",1.3845,6.1435,2.0321,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",-0.8738,6.1435,2.0321,1.57079633,0,3.14159265,1,1,1},
})
addBuilding("house_1s_4r_angled_a_dobesovicko","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/dobesovicko/house_1s_4r_angled_a_dobesovicko.cgf",0,0,0.0728,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-full-plaster.cgf",-0.7151,-2.7016,0.0928,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-full-plaster.cgf",1.4854,1.6068,0.0705,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-full-plaster.cgf",2.9747,-0.5723,0.0788,1.57079233,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",-2.5911,-4.7661,1.5043,1.57079733,-9.99712917e-07,1.57022133,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",1.4278,-8.646,1.5465,1.57079633,0,-3.14158983,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",1.4173,5.8926,1.5919,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",-2.5901,-7.2798,1.4666,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",3.2247,-6.7106,1.5131,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",-2.8401,-0.4946,1.4474,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",-0.641,-8.646,1.5791,1.57079633,0,-3.14158983,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",-1.1404,5.8926,1.576,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_a2.cgf",7.175,1.608,0.081,1.5696989,1.93999815e-07,0.000353553171,1,1,1},
})
addBuilding("house_1s_4r_angled_a_mirrored","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_1s_4r_angled_a_mirrored.cgf",0,0,0.1072,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-full-plaster.cgf",-3.1994,-0.5725,0.0705,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-half-plaster.cgf",0.7553,-2.9667,0.1937,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-half-plaster.cgf",-1.4447,5.8924,1.5878,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-half-plaster.cgf",2.8647,-0.5312,1.5878,1.57079633,0,1.57066833,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-half-plaster.cgf",1.0994,5.8933,1.5878,1.57079633,0,-0.000616596903,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",-1.4162,-8.9208,1.5878,1.57079633,0,0.00076367505,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",-3.1994,-6.7245,1.5878,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",2.6155,-4.7415,1.5878,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",2.6164,-7.2924,1.5878,1.57079633,0,-1.57144433,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",0.6815,-8.9219,1.5878,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_a.cgf",-7.1637,1.6078,0.0371,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_a.cgf",-1.4078,1.6066,0.1674,1.57079633,0,-0,1,1,1},
})
addBuilding("house_1s_4r_angled_a_mirrored_short","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_1s_4r_angled_a_mirrored_short.cgf",0,0,0.1072,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-full-plaster.cgf",-3.1994,-0.5725,0.0705,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-half-plaster.cgf",1.0994,5.8933,1.5878,1.57079633,0,-0.000616596903,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-half-plaster.cgf",2.8647,-0.5312,1.5878,1.57079633,0,1.57066833,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-half-plaster.cgf",-1.4447,5.8924,1.5878,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_a.cgf",-7.1637,1.6078,0.0371,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_a.cgf",-1.4078,1.6066,0.1674,1.57079633,0,-0,1,1,1},
})
addBuilding("house_1s_4r_angled_c","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_1s_4r_angled_c.cgf",0,0,0.0391,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",2.6725,-0.114,0.1712,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",0.4155,1.7784,0.1974,1.57079633,0,3.14158983,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-1.6018,-1.9747,0.0223,1.57079633,0,3.14158983,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",1.2307,-1.9747,0.0223,1.57079633,0,3.14158983,1,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",0.4698,7.493,3.6406,1.57143272,-3.58342003e-07,0.00557059461,0.74643,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",-0.1737,7.4986,1.6491,1.57143272,-3.58342003e-07,0.00557059461,0.74643,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",-1.5367,7.4986,1.6491,1.57143272,-3.58342003e-07,0.00557059461,0.74643,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",-0.8126,7.493,3.6406,1.57143272,-3.58342003e-07,0.00557059461,0.74643,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",1.2212,7.4986,1.6491,1.57143272,-3.58342003e-07,0.00557059461,0.74643,1,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",-3.0249,0.1653,1.8991,1.57114433,4.87199977e-08,1.57051633,0.63292,1.00023,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",2.6743,-4.084,1.911,1.57114433,4.87199977e-08,-1.57107633,0.6835,1.00023,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",-3.0249,-5.5345,1.8991,1.57114433,4.87199977e-08,1.57051633,0.63292,1.00023,1},
})
addBuilding("house_1s_4r_angled_c_mirrored","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_1s_4r_angled_c_mirrored.cgf",0,0,0.0391,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",1.2307,1.9342,0.0223,1.57079633,0,2.82842625e-06,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",0.4155,-1.8189,0.1974,1.57079633,0,2.82842625e-06,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",2.6725,0.0806,0.1712,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-1.6018,1.9342,0.0223,1.57079633,0,2.82842625e-06,1,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",-0.8126,-7.5243,3.6406,1.57143272,3.58342003e-07,3.13602206,0.74643,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",0.4698,-7.5243,3.6406,1.57143272,3.58342003e-07,3.13602206,0.74643,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",-1.5367,-7.5299,1.6491,1.57143272,3.58342003e-07,3.13602206,0.74643,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",1.2212,-7.5299,1.6491,1.57143272,3.58342003e-07,3.13602206,0.74643,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",-0.1737,-7.5299,1.6491,1.57143272,3.58342003e-07,3.13602206,0.74643,1,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",2.6743,4.0435,1.911,1.57114633,-4.93499976e-08,-1.57051433,0.6835,1.00022,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",-3.0249,5.494,1.8991,1.57114633,-4.86499975e-08,1.57107433,0.63292,1.00023,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",-3.0249,-0.1979,1.8991,1.57114633,-4.86499975e-08,1.57107433,0.63292,1.00023,1},
})
addBuilding("house_1s_4r_b","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_1s_4r_b.cgf",0,0,0.4146,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/door_attic_house_1s_4r_b_static.cgf",-2.6582,8.5388,5.6697,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d_half-white.cgf",-1.8306,-3.3562,1.1654,1.57080189,-0.0082010456,-3.14156863,1,1.04,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d-dark.cgf",0.0329,6.5163,0.7424,1.57140903,0.00383937245,1.5695965,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d.cgf",1.3397,1.9173,3.9381,1.57140921,0.00383854585,-0.00120090728,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d.cgf",-2.0665,1.9112,1.1385,1.57140921,0.00383854585,-0.00120090728,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d_half-white_mirror.cgf",-3.2212,-0.7104,1.2273,1.57075776,0.00213490828,1.56558327,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",-3.4418,-4.9365,1.9519,1.57079622,0.00801602903,-1.57431636,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",1.0866,-9.3602,1.8951,1.57079636,0.00801579647,-0.00352142179,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",-1.5362,-9.3602,1.8937,1.57079636,0.00801579647,-0.00352142179,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",-3.4418,-7.4801,1.9494,1.57079622,0.00801602903,-1.57431636,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",-3.445,6.4703,1.9786,1.57073231,-0.00820801945,-1.57079206,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",3.1798,3.6845,1.9786,1.57073231,-0.00820801945,1.57080059,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",-1.7094,8.4598,4.6816,1.57073125,-0.00820670219,-3.14158814,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",3.1798,0.2758,2.4883,1.57073231,-0.00820801945,1.57080059,1.17588,1.00001,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",-3.445,3.7217,1.9786,1.57073231,-0.00820801945,-1.57079206,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",1.3988,8.4598,4.6816,1.57073125,-0.00820670219,-3.14158814,1,1,1},
})
addBuilding("house_1s_4r_b_mirrored","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_1s_4r_b_mirrored.cgf",0,0,0.4138,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d_half-white.cgf",-1.8351,3.3836,1.1876,1.5707921,0.000816001609,4.94957716e-05,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d_half-white.cgf",-3.2044,0.7102,1.2393,1.57077861,0.000832006063,1.57148632,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d_half-white.cgf",-2.0844,-1.9107,1.1393,1.57140923,-0.0038385424,-3.14040306,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d-dark.cgf",1.3401,-1.9184,3.9369,1.57141292,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d-dark.cgf",0.0358,-6.5197,0.7424,1.57140802,-0.00384037023,1.57199715,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",-3.4418,4.9365,1.9511,1.57079622,-0.00801602903,-1.5672763,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",1.0866,9.3602,1.8943,1.57079636,-0.00801579647,-3.13807123,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",-1.5362,9.3602,1.8929,1.57079616,-0.00801579613,-3.13802315,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",-3.4418,7.4801,1.9486,1.57079622,-0.00801602903,-1.5672763,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",-3.445,-3.7217,1.9778,1.57073231,0.00820801945,-1.57080059,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",1.4138,-8.2113,4.6808,1.57073126,0.00820811644,3.14158956,1,1,1},
{"objects/intermediates/elements/window_timber_d-small.cgf",2.9313,-3.6696,1.9778,1.57073231,0.00820801945,-1.57080059,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",-3.445,-6.4703,1.9778,1.57073231,0.00820801945,-1.57080059,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",-1.6944,-8.2113,4.6808,1.57073126,0.00820811644,3.14158956,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",2.9313,-0.2582,2.4875,1.57073231,0.00820801945,-1.57080059,1.17588,1,1},
})
addBuilding("house_1s_4r_d","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_1s_4r_d.cgf",0,0,0.0931,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-full-plaster.cgf",-1.8052,-0.8762,0.0705,1.57079633,0,-3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-3.5666,1.3105,0.1395,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_c-halfwhite.cgf",-1.7466,-8.5639,1.526,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_c-halfwhite.cgf",-3.5666,-3.3642,1.6654,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_c-halfwhite.cgf",-0.266,-8.5639,1.526,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_c-halfwhite.cgf",1.6939,-8.5639,1.5547,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_c-halfwhite.cgf",-3.5666,-5.6688,1.6654,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_d-small.cgf",3.6631,1.5321,2.4486,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_d-small.cgf",3.666,-5.0996,2.4486,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",1.1482,-8.7742,4.8123,1.57079633,0,0,0.77058,0.84286,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-1.0397,-8.7742,4.8123,1.57079633,0,0,0.77058,0.84286,1},
})
addBuilding("house_1s_4r_d_mirrored","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_1s_4r_d_mirrored.cgf",0,0,0.0931,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-full-plaster.cgf",-1.8052,0.8762,0.0705,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-3.5666,-1.2747,0.1395,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_c-halfwhite.cgf",-1.7466,8.5639,1.526,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_c-halfwhite.cgf",-3.5666,5.6688,1.6654,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_c-halfwhite.cgf",-3.5666,3.3642,1.6654,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_c-halfwhite.cgf",1.6939,8.5639,1.5547,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_c-halfwhite.cgf",-0.266,8.5639,1.526,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_d-small.cgf",3.666,5.0996,2.4486,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_d-small.cgf",3.6631,-1.5321,2.4486,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",1.1482,8.7742,4.8123,1.57079633,0,3.14159265,0.77058,0.84286,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-1.0397,8.7742,4.8123,1.57079633,0,3.14159265,0.77058,0.84286,1},
})
addBuilding("house_1s_6r_a","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_1s_6r_a.cgf",0,0,0.3527,0,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-pasparta.cgf",1.2125,9.6605,2.7872,1.57054743,3.35104128e-07,-3.13889999,0.73918,1,1},
{"objects/intermediates/elements/window_timber_a_big-half-white.cgf",-0.1988,9.407,1.5464,1.57054743,3.35104128e-07,0.00269266393,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-half-white.cgf",3.9079,6.8589,1.5464,1.57054833,3.34056057e-07,-1.56810233,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-half-white.cgf",2.6592,9.407,1.5464,1.57054743,3.35104128e-07,0.00269266393,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-half-white.cgf",3.9054,4.5707,1.5464,1.57054833,3.34056057e-07,-1.56810233,1,1,1},
{"objects/intermediates/elements/doorway_timber_a2.cgf",-1.5947,7.5889,0.2304,1.57922936,3.01548322e-07,1.57001332,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",4.254,-1.9799,1.4285,1.57080733,-9.90820301e-07,1.56912733,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",4.254,-7.3952,1.163,1.57080733,-9.90820301e-07,1.56912733,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-4.4625,0.7132,1.444,1.57080733,-2.9908089e-06,-1.57246733,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-2.7905,1.7443,1.444,1.57080906,-1.40358414e-06,-0.0016701865,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",4.2494,-4.7831,3.6675,1.57080733,-9.90820301e-07,1.56912733,1,1,1},
{"objects/intermediates/elements/window_plaster_c.cgf",-2.7551,9.8044,1.6562,1.57080905,1.0638001e-08,3.13992105,0.51031,0.51031,1},
{"objects/intermediates/elements/window_plaster_c.cgf",4.2349,-8.0727,3.8301,1.57080833,1.0031993e-08,1.56912433,0.51031,0.51031,1},
{"objects/intermediates/elements/window_plaster_c.cgf",-4.4617,-1.9209,1.9147,1.57080833,1.0020013e-08,-1.57246633,0.73399,0.73399,1},
})
addBuilding("house_1s_6r_b","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_1s_6r_b.cgf",0,0,0.9715,0,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",-3.8929,6.9426,2.5809,1.57079633,0,1.57174433,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",-3.9015,4.2876,2.5809,1.57079633,0,1.57174433,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",-1.8746,9.3978,2.5809,1.57079633,0,0.000950351148,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",0.4218,9.3996,2.5809,1.57079633,0,0.000950351148,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-4.2727,0.0097,2.0454,1.55682378,-7.88798079e-07,-1.55516378,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-4.2403,-5.2612,3.6913,1.57474333,-1.17395998e-06,-1.56868132,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-2.2956,1.3348,2.0562,1.58299969,-6.1583389e-07,0.00496822564,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-4.2401,-7.4842,1.1713,1.5568242,-1.2311961e-06,-1.56868227,1,1,1},
{"objects/intermediates/elements/window_plaster_c.cgf",-4.2458,-8.242,4.0106,1.57920936,-6.34864306e-07,-1.56898131,0.57691,0.57691,1},
})
addBuilding("house_2s_5r_a","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_2s_5r_a.cgf",0,0,0.5226,0,0,0,1,1,1},
{"objects/intermediates/elements/stairs_250_a.cgf",1.722,-7.6341,0.036,0,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b_dualside.cgf",-3.7583,-0.7805,1.6541,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b_dualside.cgf",4.2417,0.816,1.6541,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",2.7231,-1.9521,1.163,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",1.9166,2.9189,1.6541,1.57079633,-0,0,1,1,1},
{"objects/intermediates/elements/climbthrough-window_60_a.cgf",-3.7583,-5.4358,3.5417,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_c.cgf",1.7217,10.2852,1.759,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_c.cgf",-1.1229,10.2852,1.759,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_c.cgf",0.3637,10.2852,3.1581,1.57079633,0,3.14159265,0.5786,0.5786,1},
{"objects/intermediates/elements/window_timber_c.cgf",-3.7583,6.9909,1.8818,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_c.cgf",4.2417,7.022,1.8818,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-3.7583,-3.9642,1.9043,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",4.2417,-7.143,4.392,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",1.4831,-9.7147,4.4249,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-0.9839,-9.7147,1.9253,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",4.2417,-4.6098,4.392,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",0.2072,-9.7147,6.8933,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-0.9839,-9.7147,4.4249,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",4.2417,-7.143,1.8934,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",1.4831,-9.7147,1.9253,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",4.2417,-4.6098,1.8934,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-3.7583,0.9784,3.3059,1.57079633,0,-1.57079633,1,1,1},
{"objects/manmade/structures/living/houses/house_2s_5r_a_part2.cgf",-0.00475,0.00253,0.5226,0,0,0,0.995997,0.995997,1},
})
addBuilding("house_2s_5r_a_ver2","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_2s_5r_a_ver2.cgf",0,0,0.5226,0,0,0,1,1,1},
{"objects/intermediates/elements/stairs_250_a.cgf",1.722,-7.6341,0.036,0,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",1.9166,2.9189,1.6541,1.57079633,-0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",2.7231,-1.9521,1.163,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",4.2417,0.816,1.6541,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-3.7583,-0.7805,1.6541,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/climbthrough-window_60_a.cgf",-3.7583,-5.4358,3.5417,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_c.cgf",1.7217,10.2852,1.759,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_c.cgf",4.2417,7.022,1.8818,1.57079633,0,1.57079633,1.05263,1,1},
{"objects/intermediates/elements/window_timber_c.cgf",-3.7602,6.9909,1.8818,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_c.cgf",0.3637,10.2852,3.1581,1.57079633,0,3.14159265,0.5786,0.5786,1},
{"objects/intermediates/elements/window_timber_c.cgf",-1.1229,10.2852,1.759,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",1.4831,-9.7147,4.4249,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",1.4831,-9.7147,1.9253,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",4.2417,-4.6098,1.8934,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-0.9839,-9.7147,1.9253,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",4.2417,-4.6098,4.392,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",0.2072,-9.7147,6.8933,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-0.9839,-9.7147,4.4249,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-3.7583,-3.9642,1.9043,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",4.2417,-7.143,4.392,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",4.2417,-7.143,1.8934,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",0.9423,10.3505,6.4705,1.57079633,0,3.14159265,1,0.83144,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-0.4683,10.3505,6.471,1.57079633,0,3.14159265,1,0.8378,1},
})
addBuilding("house_2s_5r_d","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_2s_5r_d.cgf",0,0,4.4938,0,0,0,1,1,1},
{"objects/intermediates/elements/chimney_b.cgf",2.9197,1.1685,7.9957,0,0,-1.55334189,1.1118,1.02,1.02},
{"objects/manmade/structures/living/houses/house_2s_5r_d_cellar_a.cgf",0,0,4.4938,0,0,0,1,1,1},
{"objects/intermediates/elements/window_roof_a.cgf",-2.5761,-3.3292,9.5006,-0.855210042,0,1.57079633,1,1,1},
{"objects/manmade/common_furniture/bucket/bucket_b.cgf",-2.5843,-1.6236,4.8296,0,0,2.12930131,1,1,1},
{"objects/manmade/common_furniture/barrels/barrel_a.cgf",-3.2077,-2.0007,4.3676,0,-0,-2.12930306,1,1,1},
{"objects/intermediates/elements/doorway_blocks_a.cgf",1.7742,-11.0783,1.2475,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_blocks_a.cgf",-3.1687,-13.9997,1.8602,1.57079633,0,3.14159265,1,1,1},
{"objects/manmade/common_furniture/crates/crate_long.cgf",-2.5669,-1.9326,4.3827,0,0,-1.57079633,0.9025,0.9025,0.9025},
{"objects/manmade/common_furniture/sacks/sack_empty_a.cgf",-3.2717,-2.0164,5.3276,0,0,0.157079494,0.74874,0.74874,0.74874},
{"objects/manmade/common_furniture/crates/crate_short_lid.cgf",-2.5471,-1.9302,4.3818,0,0,1.69296982,1.14617,0.84835,0.9025},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d.cgf",2.0981,-2.4971,5.1364,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d.cgf",-3.9496,-0.5582,5.1364,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d.cgf",-1.8299,3.0126,5.1364,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_b.cgf",4.0504,0.6488,5.9635,1.57079633,0,1.57079633,1,1.04151,1},
{"objects/intermediates/elements/window_timber_a.cgf",-3.9645,8.4937,5.7088,1.57079633,0,-1.57079633,0.94891,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",-2.661,10.8946,5.8678,1.57079633,0,3.14159265,0.94891,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",-1.1928,10.8946,5.8678,1.57079633,0,3.14159265,0.94891,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",-3.9645,-6.1134,5.7088,1.57079633,0,-1.57079633,0.94891,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",2.0285,10.8946,5.8678,1.57079633,0,3.14159265,1.00465,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",-3.9645,-4.0838,5.7088,1.57079633,0,-1.57079633,0.94891,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",4.0545,-6.045,5.7088,1.57079633,0,1.57079633,0.94891,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",-3.9645,5.6216,5.7088,1.57079633,0,-1.57079633,0.94891,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-4.1645,9.0243,8.416,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-1.8099,11.1491,8.5916,1.57079633,0,3.14159265,1,0.74574,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",1.9594,11.1491,8.5867,1.57079633,0,3.14159265,1,0.74574,1},
})
addBuilding("house_2s_9r_b","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_2s_9r_b_int.cgf",0,0,0.0627,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_2s_9r_b.cgf",0,0,0.0627,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",2.8296,-2.315,1.0651,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",-0.5443,1.1326,1.0651,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",-2.0152,-0.8471,1.0651,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",-0.299,4.5644,1.0651,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",1.1866,-3.9316,1.0651,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",2.8582,7.0732,1.0651,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",2.7683,-6.6505,1.0825,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",0.7512,-9.9015,1.0825,1.57079633,0,0,0.88086,1,1.13525},
{"objects/intermediates/elements/window_townhouse-b.cgf",-3.0561,-9.9015,1.0825,1.57079633,0,0,0.88086,1,1.13525},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-5.0318,-0.6156,1.9239,1.57016032,-0.000643988464,-1.57076012,0.87286,0.87286,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-1.0428,9.9803,2.0722,1.57079633,0,-3.14159265,0.87376,0.87376,1},
{"objects/intermediates/elements/window_timber_c-darker.cgf",2.7381,3.5435,1.4549,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",1.2979,-3.4857,4.531,1.57079633,0,3.14157568,1.05385,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-2.7545,0.9677,4.531,1.57079633,0,3.14157568,1.05385,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-1.2032,5.1172,4.531,1.57079633,0,3.14157568,1.05385,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",0.752,-9.9464,5.0678,1.57079633,0,-2.54558362e-05,0.92931,0.84295,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-3.0214,-9.9464,5.0678,1.57079633,0,-2.54558362e-05,0.95537,0.84162,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",2.8466,3.106,5.0757,1.57079633,0,1.57077633,0.86032,0.88119,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",2.8465,-6.0773,5.0399,1.57079733,-9.99987e-07,1.57076933,0.86032,0.85131,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",2.8465,6.1243,5.0399,1.57079733,-9.99987e-07,1.57076933,0.96474,0.88119,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",2.8465,0.1518,5.0757,1.57079733,-9.99987e-07,1.57076933,0.86032,0.88119,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",0.7344,10.05,5.0789,1.57079633,0,3.14099868,1.17356,0.97411,1},
})
addBuilding("house_2s_9r_c","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_2s_9r_c.cgf",0,0,0.1085,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_2s_9r_c_int.cgf",-0,0,0.1085,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-0.1576,1.0444,1.2091,1.57079633,0,-3.14159265,1,1,1.00078},
{"objects/intermediates/elements/doorway_plaster_b.cgf",1.137,-3.3214,1.2091,1.57079633,0,-3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-0.1576,5.2431,1.2091,1.57079633,0,-3.14159265,1,1,1.15047},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-1.0889,-0.734,1.2298,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",2.7683,-6.6505,1.1283,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",0.7512,-9.9015,1.1283,1.57079633,0,0,0.88086,1,1.13525},
{"objects/intermediates/elements/window_townhouse-b.cgf",-3.0561,-9.9015,1.1283,1.57079633,0,0,0.88086,1,1.13525},
{"objects/intermediates/elements/doorway_wooden_b.cgf",2.7683,-2.1952,1.1952,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_wooden_b.cgf",2.7683,7.2546,1.1897,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_c-darker.cgf",2.7381,3.5435,1.5007,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_c-darker.cgf",0.8589,9.8628,1.5007,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_c-darker.cgf",-3.1346,9.8628,1.5007,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-1.2032,5.1172,4.5768,1.57079633,0,3.14157568,1.05385,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",2.8466,3.5361,4.5372,1.57079633,0,1.57078033,1.05385,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-1.2032,0.9676,4.5768,1.57079633,0,3.14157568,1.05385,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",1.2979,-3.4857,4.5768,1.57079633,0,3.14157568,1.05385,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",2.8465,0.1518,5.1215,1.57079733,-9.99987e-07,1.57076933,0.86032,0.88119,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",2.8465,-6.0773,5.0857,1.57079733,-9.99987e-07,1.57076933,0.86032,0.85131,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",2.8465,6.1243,5.0857,1.57079733,-9.99987e-07,1.57076933,0.96474,0.88119,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-3.0214,-9.9464,5.1136,1.57079633,0,-2.54558362e-05,0.95537,0.84162,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",0.752,-9.9464,5.1136,1.57079633,0,-2.54558362e-05,0.92931,0.84295,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",0.7344,10.05,5.1247,1.57079633,0,3.14099868,1.17356,0.97411,1},
})
addBuilding("house_2s_9r_c_mirrored","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_2s_9r_c_mirrored.cgf",0,0,0.0064,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_2s_9r_c_mirrored_int.cgf",0,0,0.0064,0,0,0,1,1,1},
{"objects/manmade/common_fixtures/fireplaces/stone_stove.cgf",-2.7107,2.6627,0.033,0,0,0,1.29,1,1},
{"objects/manmade/task_specific_props/food_processing/cooking/fireplace_wood_b.cgf",-3.1272,2.4395,0.7736,0,0,0,1,1,1},
{"objects/manmade/task_specific_props/food_processing/cooking/fireplace_wood_b.cgf",-2.2984,2.4395,0.7736,0,0,-1.01229135,1,1,1},
{"objects/manmade/structures/living/houses/door_attic_house_1s_4r_b_static.cgf",1.3233,10.1052,6.4645,0,0,0.244345451,0.92,0.92,0.874},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-1.0916,0.7991,1.163,1.57079732,-5.00222008e-06,1.57526133,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/husova/block_03/pulley_a.cgf",1.8715,10.8203,9.2181,0,0,1.37880924,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-c-dark.cgf",3.1934,-3.0791,4.5365,1.57079633,0,1.57081633,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-c.cgf",0.2885,-0.8706,1.1413,1.57079633,-1.41421312e-05,-3.14157568,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-c-halfwhite.cgf",3.1934,2.4336,1.1401,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-c-dark.cgf",1.8599,3.5905,4.5365,1.57079633,0,-3.14157003,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-c.cgf",1.6266,3.595,1.1335,1.57079633,-1.41421312e-05,-3.14157568,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-c-dark.cgf",-0.2055,-0.8706,4.695,1.57079633,0,-3.14157003,1,1.04936,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-c-dark.cgf",-0.2055,-5.0209,4.6819,1.57079633,0,-3.14157003,1,1.04551,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-c-halfwhite.cgf",3.1934,-6.8724,1.1302,1.57079633,0,1.57081633,1,1,1},
{"objects/intermediates/elements/window_timber_c-thin-halfwhite.cgf",0.918,-9.9501,1.7063,1.57230529,4.80587925e-07,0.00123743756,0.84809,1,1},
{"objects/intermediates/elements/window_timber_c-thin-halfwhite.cgf",-1.9351,-9.9503,1.7184,1.57230529,4.80587925e-07,0.00123743756,0.8234,1,1},
{"objects/intermediates/elements/window_timber_c-halfwhite.cgf",-2.2745,9.5512,1.6989,1.57160243,1.69637147e-05,1.69773947e-05,1,1,1},
{"objects/intermediates/elements/window_timber_c-darker.cgf",3.4462,5.9789,5.0656,1.57079833,-2.20000129e-11,1.57081833,1,1,1},
{"objects/intermediates/elements/window_timber_c-darker.cgf",3.4462,0.6553,5.0668,1.57079833,-2.20000129e-11,1.57081833,1,1,1},
{"objects/intermediates/elements/window_timber_c-darker.cgf",-4.5571,-3.1715,5.0346,1.57079833,-1.79999904e-11,-1.57077833,1,1,1},
{"objects/intermediates/elements/window_timber_c-darker.cgf",-2.1946,10.0451,5.1614,1.57079774,-1.60000127e-11,-3.14157003,1,1,1},
{"objects/intermediates/elements/window_timber_c-darker.cgf",1.1929,10.0451,5.1614,1.57079774,-1.60000127e-11,-3.14157003,1,1,1},
{"objects/intermediates/elements/window_timber_c-darker.cgf",3.4462,-6.4766,5.0802,1.57079833,-2.20000129e-11,1.57081833,1,1,1},
{"objects/intermediates/elements/window_timber_c-halfwhite.cgf",1.1775,9.5512,1.6989,1.57160243,1.69637147e-05,1.69773947e-05,1,1,1},
{"objects/intermediates/elements/window_timber_c-halfwhite.cgf",3.195,6.6565,1.5474,1.57161233,-9.79199838e-09,-1.57077233,1,0.99989,1.00011},
{"objects/intermediates/elements/window_timber_c-halfwhite.cgf",3.195,-3.3495,1.5474,1.57161233,-9.79199838e-09,-1.57077233,1,0.99989,1.00011},
{"objects/intermediates/elements/window_timber_c-darker.cgf",1.1156,-9.9519,5.1726,1.57079774,-1.40000111e-11,1.97989977e-05,1,1,1},
})
addBuilding("house_city_2s_arc_a","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_city_2s_arc_a_cellar.cgf",0,0,0,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_arc_a.cgf",0,0,0,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_arc_a_int.cgf",0,0,0,0,0,0,1,1,1},
{"objects/characters/assets/doors/lvl3_doors_double_a_right.cgf",-3.7047,-7.1636,0.0539,0,0,3.14159265,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_arc_a_bottom.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-a_100.cgf",2.9135,-7.4337,1.1708,1.57851372,-4.72673977e-07,0.00342100784,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_100.cgf",-2.6154,-7.45,1.6164,1.57079633,-1.41421312e-06,-1.41421312e-06,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",-3.2775,9.5229,6.2049,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",2.3857,-12.4364,6.1981,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",-2.5732,-12.4389,6.2034,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-f_60.cgf",0.6928,-3.6741,1.17,1.57079633,0,-1.57080033,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",-0.8963,-2.7494,6.1707,1.57079633,0,1.56972833,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",-1.5001,4.5035,1.1713,1.57213134,-2.79300256e-07,-1.5628873,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",2.664,2.2504,1.1713,1.57213417,5.58139308e-07,-0.000834385322,1,1,1.01461},
{"objects/intermediates/elements/climbthrough-window_100_a.cgf",1.9111,9.5257,1.0308,1.57967626,4.20935825e-07,3.13449039,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",-0.8812,5.6693,6.0726,1.57037733,-2.56901951e-07,1.57434333,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",2.2915,-3.8668,6.0726,1.57037772,7.42367273e-07,-3.13804581,1,1,1},
{"objects/intermediates/elements/niche_shelf-a.cgf",4.9087,3.464,6.4625,1.57084452,1.5678887,-1.57181728,1,1,1},
{"objects/intermediates/elements/niche_shelf-a.cgf",-2.6435,2.3007,6.4625,-0.000153230653,1.56789033,-1.57201956,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",1.5961,-11.7956,10.7378,1.58181737,-3.22880335e-07,-3.1379411,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-1.6127,-11.8113,10.695,1.57748847,4.01200207e-09,-3.13229553,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_60.cgf",1.9677,9.5046,6.6029,1.56473216,4.66675885e-07,3.13894806,1,1,1.6533},
{"objects/intermediates/elements/niche_candle-a.cgf",-0.8838,3.303,6.4223,0,1.57079633,0,1,1,1},
{"objects/intermediates/elements/niche_candle-a.cgf",1.285,-0.2581,1.5962,0,1.57079633,0,1,1,1},
{"objects/intermediates/elements/niche_candle-a.cgf",-5.085,-0.3193,1.5962,3.14032173,1.55812913,3.14152384,1,1,1},
})
addBuilding("house_city_2s_arc_b","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_city_2s_arc_b.cgf",0,0,5.2529,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_arc_b_int.cgf",0,0,5.2529,0,0,0,1,1,1},
{"objects/characters/assets/doors/lvl3_doors_double_a_right.cgf",-11.2243,-2.2801,5.2147,0,0,1.57079633,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_arc_b_bottom.cgf",0,0,5.2529,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_arc_b_cellar.cgf",0,0,5.2529,0,0,0,1,1,1},
{"objects/characters/assets/doors/lvl4_doors_double_a_right.cgf",5.4784,-3.5105,5.2147,0,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",10.6915,2.5943,11.8511,1.57079233,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",10.7057,-2.4924,11.8511,1.57079233,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_blocks_a_100.cgf",-8.2806,-1.1586,1.2475,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/doorway_blocks_a_100.cgf",-6.1976,3.6592,1.2475,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_blocks_a_100.cgf",-8.2806,6.0414,1.2475,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-1.1246,1.8418,11.3349,1.57079633,-0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_100.cgf",5.7664,-2.4473,6.7928,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_100.cgf",-11.5129,-3.3459,6.7928,1.57079633,0,-1.57079433,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_60.cgf",-0.6317,3.6868,6.5147,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",-7.9409,-1.7586,6.3556,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-7.9772,-1.1577,8.3505,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-11.4978,1.6535,7.1931,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/niche_shelf-a.cgf",-2.7741,5.0414,6.7602,0,1.57079633,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",-6.314,4.1315,7.2958,1.57079633,0,-1.57079633,1,1,1.28238},
{"objects/intermediates/elements/window_townhouse-p_100.cgf",5.7618,3.1837,6.5686,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-p_100.cgf",5.7749,1.9822,6.5686,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-10.8552,4.2473,11.5777,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-10.8552,1.3603,11.5777,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-10.8552,2.7899,13.2653,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_60.cgf",-11.4309,-3.323,11.7521,1.60311908,3.22232086e-07,-1.5526237,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",-0.1687,0.9087,11.2416,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",-5.5236,-1.1174,11.2416,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",-3.6581,-2.214,11.2416,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",4.2029,-0.4105,11.2416,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",-8.1229,-0.1666,11.2416,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",-0.1687,-1.3144,11.2416,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/niche_candle-a.cgf",-2.7597,2.4414,6.8894,0,1.57079633,0,1,1,1},
{"objects/intermediates/elements/niche_candle-a.cgf",-2.7597,2.4414,6.8894,0,1.57079633,0,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-3.5418,-1.7586,8.7029,1.57079633,0,0,1,1,1},
})
addBuilding("house_city_2s_arc_c","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_city_2s_arc_c.cgf",0,0,3.6924,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_arc_c_cellar.cgf",0,0,3.6924,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_arc_c_int.cgf",0,0,3.6924,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_arc_c_bottom.cgf",0,0,3.6924,0,0,0,1,1,1},
{"objects/characters/assets/doors/lvl4_doors_townhouse_i_h_4_doorway.cgf",4.1627,8.7958,3.714,0,0,0,1,1,1},
{"objects/characters/assets/doors/lvl4_doors_townhouse_i_h_2_doorway.cgf",3.6839,-6.4559,3.714,0,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-a_100.cgf",-2.7482,-7.3062,4.823,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-h_100.cgf",3.1399,9.6938,5.261,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-h_100.cgf",2.6868,-7.3062,5.261,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_blocks_c-100.cgf",2.1304,7.1933,1.3124,1.57079774,-1.07200024e-09,-3.14007662,1,1,1},
{"objects/intermediates/elements/doorway_blocks_c-100.cgf",-5.9,5.0559,1.3586,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",0.5,7.8918,4.8094,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",-0.1,-1.5596,1.3124,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_100.cgf",-3.7026,9.6938,10.5331,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_100.cgf",-3.7,9.6938,7.538,1.57079774,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_60.cgf",0.5,-0.6073,5.1427,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_60.cgf",3.3393,-12.3062,10.2259,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_60.cgf",-3.0665,-12.3062,10.2259,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_60.cgf",0.1366,-12.3062,10.2259,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_60_half-red.cgf",2.2996,9.6938,10.2259,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",-1.5,-7.4549,9.7313,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",2,-2.4496,9.7313,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",3.2559,-4.4562,9.7313,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",3.1978,-0.2062,9.7313,1.57079633,0,3.14159265,1,1,1},
})
addBuilding("house_city_2s_arc_d","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_city_2s_arc_d_int.cgf",0,0,3.515,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_arc_d_cellar.cgf",0,0,3.515,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_arc_d.cgf",0,0,3.515,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_arc_d_bottom.cgf",0,0,3.515,0,0,0,1,1,1},
{"objects/characters/assets/doors/lvl4_doors_townhouse_i_h_4_doorway.cgf",-4.4748,-5.8812,3.5465,0,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-i_100.cgf",-3.3998,-6.3056,3.6025,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-h_100.cgf",-3.6183,10.6772,5.1043,1.57079633,0,-3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",3.2376,-6.3387,4.621,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",3.5692,-0.9416,1.125,1.57171557,6.4999946e-09,3.14157851,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",4.3211,4.7806,4.6347,1.57079916,4.43999714e-10,3.1412787,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",4.3397,-0.2359,4.6347,1.57079916,4.43999714e-10,-0.000313955311,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",-1.7795,6.0238,4.6347,1.57079833,3.13999937e-10,-1.57111033,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",1.845,-1.1094,9.7008,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",1.7872,3.0802,4.6347,1.57079833,3.13999937e-10,-1.57111033,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",-3.2205,-11.2856,9.6856,1.57028862,3.87720057e-07,0.00152735086,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",-0.0453,-11.2856,9.6856,1.57028862,3.87720057e-07,0.00152735086,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",2.9934,-11.2802,9.6856,1.57028862,3.87720057e-07,0.00152735086,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_60.cgf",-1.7657,-3.0743,4.9659,1.57640835,6.7899152e-07,-1.57674035,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",3.0544,10.6656,5.7815,1.57079774,5.02199748e-09,3.13449046,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",0.3181,10.6656,5.7911,1.57079774,1.23400004e-09,3.13984751,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-0.0363,-11.299,17.1637,1.57545759,1.03361313e-06,-0.00408426252,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-2.031,-11.299,14.3373,1.57545759,1.03361313e-06,-0.00408426252,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",2.0184,-11.299,14.3373,1.57545759,1.03361313e-06,-0.00408426252,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-1.2239,10.0239,9.9766,1.57545759,1.03361313e-06,-0.00408426252,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-2.6396,10.0169,11.6221,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-4.0934,10.0269,9.9766,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_60.cgf",2.9917,10.6028,9.9014,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",-4.0842,-2.678,9.5995,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",-2.656,-0.2453,9.5786,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",0.8223,-2.678,9.5995,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",0.3186,6.6341,9.5786,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",-0.7091,-6.7523,9.5786,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",-1.1957,2.824,9.5995,1.57079633,0,0,1,1,1},
})
addBuilding("house_city_2s_noarc_a","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_city_2s_noarc_a_cellar.cgf",0,0,4.9378,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_noarc_a_int.cgf",0,0,4.9378,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_noarc_a_middle.cgf",0,0,4.9378,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_noarc_a.cgf",0,0,4.9378,0,0,0,1,1,1},
{"objects/characters/assets/doors/lvl4_doors_double_a_right.cgf",-3.5689,-10.7053,5.0204,0,-0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-a_100.cgf",2.5415,-11.005,6.0935,1.5705632,-0.00349048523,-0.00174473539,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_100.cgf",-2.5214,-11.0035,6.5296,1.57080361,-0.00349027549,-0.00174515497,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_60.cgf",3.4517,-1.5975,6.3992,1.57079774,0,-0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-f_100.cgf",-3.3596,11.0047,6.053,1.57168728,-5.55799972e-07,-3.1371704,1,1,1},
{"objects/intermediates/elements/doorway_blocks_c.cgf",3.5895,-3.1434,1.2214,1.56666682,-7.1844952e-07,3.1391899,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",-3.7928,-1.5975,6.0792,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",-0.3709,1.9113,6.0626,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",-1.2356,-0.9833,11.0012,1.57756053,1.00738418e-06,3.13794962,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",1.5031,3.8024,10.9713,1.57755935,-6.81098169e-07,-1.57443935,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",2.8673,11.0018,6.3219,1.57157273,1.43838088e-07,3.14122213,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_60.cgf",-3.2676,-10.9953,11.4822,1.57079187,0.00349027797,-0.0017423216,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_60.cgf",-0.061,-10.9967,11.4788,1.57079187,0.00349027797,-0.0017423216,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_60.cgf",2.3706,10.9996,11.4393,1.57079187,0.00349027797,3.13985033,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_60.cgf",3.127,-11.0109,11.4751,1.57079187,0.00349027797,-0.0017423216,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_60.cgf",-2.9042,11.0043,11.4393,1.57079187,0.00349027797,3.13985033,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",-1.2546,5.0661,10.9745,1.57080363,-0.00349027543,3.13983618,1,1,1},
})
addBuilding("house_city_2s_noarc_b","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_city_2s_noarc_b_int.cgf",0,0,5.22,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_noarc_b.cgf",-0,0,5.22,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_noarc_b_middle.cgf",0,0,5.2222,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_noarc_b_cellar.cgf",0,0,5.2222,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_blocks_c-100.cgf",2.991,-11.0395,1.3124,1.57079774,1.41421312e-06,1.41421512e-06,1,1,1},
{"objects/intermediates/elements/doorway_blocks_c-100.cgf",2.9828,9.2648,1.3176,1.57079774,2.82711582e-06,-3.13974003,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_100.cgf",-4.2912,-3.0352,6.6784,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_60.cgf",1.6836,1.6787,6.6791,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-f_100.cgf",-0.0163,-11.0341,6.3521,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-f_60.cgf",3.3931,3.7659,6.3416,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-f_60.cgf",3.337,-0.4341,6.3416,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/window_townhouse-h_100.cgf",3.2034,-11.0341,6.9869,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/window_townhouse-h_100.cgf",-3.6286,-11.0341,6.9869,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",2.991,-2.0363,1.3471,1.57079916,3.99999752e-12,3.14158983,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",2.8835,10.9659,6.3521,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",1.1835,1.8661,11.2571,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",-4.1331,-2.3341,11.2571,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",-3.7245,3.1659,11.2571,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",-0.1326,-11.0341,11.3271,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",3.0674,-11.0341,11.3271,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",-3.3326,-11.0341,11.3271,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-1.988,10.9659,6.9918,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-1.7312,-10.4341,15.7907,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",1.6968,-10.4341,15.7907,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_60.cgf",2.3613,10.9659,11.762,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_60.cgf",-2.8984,10.9659,11.762,1.57079633,0,3.14159265,1,1,1},
})
addBuilding("house_city_2s_noarc_c","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_city_2s_noarc_c_bottom.cgf",0,0,0.0373,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_noarc_c_middle.cgf",0,0,0.0373,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_noarc_c.cgf",0,0,0.0373,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_noarc_c_int.cgf",0,0,0.0373,0,0,0,1,1,1},
{"objects/intermediates/elements/stairs_350_rustic-a.cgf",2.7561,6.2683,0.2016,0,0,3.14159265,1,1,1},
{"objects/intermediates/elements/stairs_350_rustic-a.cgf",-2.1543,-5.7759,3.5217,0,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-3.735,-14.7504,5.3921,1.5742654,4.1701025e-07,3.14135224,1,1,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",3.7993,-14.7504,5.3921,1.5742654,4.1701025e-07,3.14135224,1,1,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-0.0099,-14.7471,5.3921,1.5742654,4.1701025e-07,3.14135224,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",0.7974,3.2343,1.1123,1.57088033,2.01600009e-09,-1.57084433,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",0.9519,3.1929,4.57,1.57079633,0,-1.57080833,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",-0.2533,-1.1048,1.0885,1.57079208,-5.40000421e-10,-0.000254558541,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",-1.7367,5.7302,1.0651,1.57079633,0,-3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",-1.9204,5.2088,4.5791,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",-0.1016,-1.0594,4.5578,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",-0.04,9.9376,4.5764,1.57079733,-1.000001e-06,1.57079733,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",1.3016,-4.3783,4.5578,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",-0.8116,-8.006,4.5578,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",-3.3038,14.7499,1.5837,1.57079633,-0,0,1.04422,1.02816,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",-3.304,14.9589,5.0439,1.57079633,-0,0,1.04422,1.02816,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",3.3692,14.9589,5.0439,1.57079633,-0,0,1.04422,1.02816,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",0.0115,14.7507,1.1132,1.57024903,3.09600124e-07,0.00113137109,1,0.99,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",0.0114,15.4307,11.517,1.57024903,3.09600124e-07,0.00113137109,1,0.99,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-0.4864,-7.8023,8.0736,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-0.478,5.7567,8.0736,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",0.7129,3.5289,8.0736,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",0.9646,-1.804,8.0736,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",0.0115,-14.7547,1.1132,1.57024903,3.09600124e-07,0.00113137109,1,0.99,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-0.0219,-15.4759,11.9205,0,-1.57079633,0,1.13459,1,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-3.6687,-14.754,1.5833,0,-1.57079633,0,1.13459,1,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",3.6155,-14.7541,1.5833,0,-1.57079633,0,1.13459,1,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",1.749,-15.2708,8.4328,0,-1.57079633,0,1.13459,1,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",1.72,15.4479,8.4328,0,-1.57079633,0,1.13459,1,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-1.6504,15.4479,8.4328,0,-1.57079633,0,1.13459,1,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",3.2928,15.0035,1.5941,0,-1.57079633,0,1.13459,1,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-1.679,-15.2709,8.4328,0,-1.57079633,0,1.13459,1,1},
})
addBuilding("house_city_2s_noarc_d","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_city_2s_noarc_d_int.cgf",0,0,0.2754,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_noarc_d.cgf",0,0,0.2754,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_noarc_d_cellar.cgf",0,0,0.2754,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_noarc_d_bottom.cgf",0,0,0.2754,0,0,0,1,1,1},
{"objects/characters/assets/doors/lvl3_doors_double_a_right.cgf",-3.7275,-10.7127,0.0487,0,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",2.5381,-10.9545,6.6172,1.57079774,-2.00000159e-12,2.82842825e-06,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-2.4899,-10.9585,6.6659,1.57079774,-2.00000159e-12,2.82842825e-06,1,1,1},
{"objects/intermediates/elements/window_townhouse-a_100.cgf",2.6621,-11.056,1.1767,1.56706704,-0.00174514146,4.25636387e-07,1,1,0.988},
{"objects/intermediates/elements/doorway_townhouse-a_100.cgf",-2.6535,-11.0033,1.6,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_100.cgf",-2.6935,11.1224,1.5092,1.57045833,-1.91200147e-09,3.14158134,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_60.cgf",-3.3477,-0.3597,1.5045,1.57168587,1.1607266e-06,0.000569928793,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",-3.2873,-1.5567,6.1654,1.57079633,1.41421312e-06,3.14157993,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",0.2955,-5.2332,6.1654,1.57079833,3.34000105e-10,1.57046233,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",-0.337,5.4298,1.171,1.57070133,-1.000807e-06,-1.57081333,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",2.1187,3.4459,6.1643,1.57156833,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",3.506,-2.166,1.1593,1.57150202,1.14770074e-07,-0.000325269205,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",-0.3364,-6.2189,1.164,1.57130633,-5.60999946e-09,-1.57077433,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",0.2988,-3.6228,1.4917,1.57777634,1.06737257e-05,1.57117637,1,1,1.06619},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",2.7748,11.118,2.1085,1.57158687,-1.60992096e-07,-3.14118536,1,1,1},
{"objects/intermediates/elements/niche_shelf-a.cgf",2.1204,-0.5135,6.3859,3.13861143,1.56730604,3.14133239,1,1,1},
{"objects/intermediates/elements/window_townhouse-p_60.cgf",-1.6541,-10.9572,10.5008,1.58177917,2.85815808e-07,0.00200821477,1,1,1},
{"objects/intermediates/elements/window_townhouse-p_60.cgf",1.4596,-10.9572,10.5008,1.58177917,2.85815808e-07,0.00200821477,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",2.3388,10.4858,8.1099,1.57078643,0.00698057206,-3.45528393e-08,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",3.7906,10.4677,6.4499,1.57078643,0.00698057206,-3.45528393e-08,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-2.132,0.2415,3.4938,1.57346386,-0.00698053234,3.13623899,1,1,1.01678},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",0.9064,10.4875,6.4498,1.57078643,0.00698057206,-3.45528393e-08,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_60.cgf",-2.9906,11.1004,6.5706,1.57079633,0,-3.14158983,1,1,1},
{"objects/intermediates/elements/window_townhouse-j.cgf",-1.1533,-10.9561,13.6281,1.5186379,1.22541804,-0.0561863366,1,1,1},
{"objects/intermediates/elements/window_townhouse-j.cgf",0.945,-10.9407,13.6281,1.5186379,1.22541804,-0.0561863366,1.00001,1.00001,1.00001},
{"objects/intermediates/elements/doorway_wooden_a.cgf",0.466,4.4376,6.0657,1.57079774,8.00000636e-12,-1.1313713e-05,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",-3.8517,4.4376,6.069,1.57079633,0,-1.1313705e-05,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",-0.6371,7.5543,6.0371,1.57079733,9.99999e-07,-1.57079533,1,1,1},
{"objects/intermediates/elements/niche_candle-a.cgf",4.9459,0.2438,1.5218,0.00396835668,1.56730604,-3.14150915,1,1,1},
{"objects/intermediates/elements/niche_candle-a.cgf",-0.765,-1.551,6.6017,3.14159265,1.57078033,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",1.2325,-2.1695,3.7096,1.56688832,0.00349461476,0.00293616144,1,1,1},
})
addBuilding("house_city_2s_noarc_e","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_city_2s_noarc_e.cgf",0,0,4.6333,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_noarc_e_int.cgf",0,0,4.6333,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_noarc_e_cellar.cgf",0,0,4.6333,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_noarc_e_middle.cgf",0,0,4.6333,0,0,0,1,1,1},
{"objects/characters/assets/doors/lvl4_doors_double_a_right.cgf",-3.8305,-10.6787,4.1899,0,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_plaster_a-prison_100.cgf",-3.6496,10.9864,7.0145,1.57079633,0,-3.14158983,0.81391,0.81391,1},
{"objects/intermediates/elements/window_plaster_a-prison_100.cgf",-0.3135,-0.4988,6.5632,1.57079633,-0,0,0.97,0.97,1},
{"objects/intermediates/elements/doorway_townhouse-k_100.cgf",-2.7705,-11.0159,5.9465,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-a_100.cgf",3.0405,-11.03,5.2639,1.57079633,0,0,1,1,1.02},
{"objects/intermediates/elements/doorway_blocks_a_100.cgf",6.0169,-3.4236,1.2475,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_blocks_a_100.cgf",-2.3862,8.4778,1.2486,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100_half-red.cgf",-2.4324,-1.0836,5.336,1.57079633,0,-1.57079633,1,1.05,1},
{"objects/intermediates/elements/doorway_townhouse-e_100_half-red.cgf",-3.5925,10.9864,5.2538,1.57079633,0,-3.14158417,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-f_100.cgf",-4.0266,-0.4988,10.282,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",3.2683,-0.4653,5.2461,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",0.5989,-6.346,1.2488,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",-2.4307,3.4722,5.3059,1.57079633,0,-1.57079633,1,1.05,1},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",0.5756,-7.2304,5.2931,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",0.5756,-2.6587,10.2559,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/climbthrough-window_100_a.cgf",0.5756,-4.8843,5.1463,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/climbthrough-window_100_a_half-red.cgf",0.9387,10.9861,5.1921,1.5593609,2.11344016e-07,-3.13660888,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",3.0561,-11.4153,10.2559,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",-0.1476,-11.4153,10.2559,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",-3.3667,-11.4153,10.2559,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/niche_shelf-a.cgf",4.9756,0.269,10.8332,0,1.57079631,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-0.4004,10.3721,10.5109,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-3.3311,10.3721,10.5153,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-1.8236,10.3721,12.2583,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_60_half-red.cgf",2.8845,10.9864,10.6957,1.57079633,0,-3.141587,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",1.6558,5.0906,10.197,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",1.026,-6.3976,10.2229,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",4.0822,1.7986,10.2015,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",-2.1667,-3.6977,10.1732,1.57079633,0,-8.48527875e-06,1,1,1},
})
addBuilding("house_city_2s_noarc_f","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_city_2s_noarc_f.cgf",0,0,0,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_2s_noarc_f_int.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",3.9136,5.6668,4.1141,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",2.153,10.7058,4.1431,1.57079491,-1.41421512e-06,3.14159124,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",1.3797,-2.8238,4.2027,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-1.6124,-2.8238,4.1973,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d_half-white.cgf",2.1354,3.9279,3.6982,1.57079774,-3.14000234e-10,-3.14114859,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-c-dark.cgf",-0.7351,8.5708,4.075,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-c-dark.cgf",-2.4351,10.4845,7.1609,1.57079633,0,3.14158983,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-c-dark.cgf",1.812,4.0657,7.1542,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_c-darker.cgf",3.9422,0.9131,7.4012,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_c-darker.cgf",1.6098,-3.0761,7.4769,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_c-darker.cgf",3.9422,7.7628,7.4012,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_c-darker.cgf",-4.0637,-0.524,7.5021,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_c-darker.cgf",-0.069,-3.0761,8.3139,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_c-darker.cgf",-1.8384,-3.0761,7.4769,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_c-darker.cgf",1.0919,10.7264,8.3775,1.57079633,0,3.13703888,0.99986,1,1.00014},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-2.2114,10.7058,4.2285,1.57079633,0,3.14158983,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",3.9136,8.7644,4.2609,1.57079633,0,1.57079633,1,1,1},
})
addBuilding("house_city_2s_noarc_g","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_city_2s_noarc_g.cgf",0,0,0.0119,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_stones_b.cgf",-0.1037,-0.6723,1.1203,1.57079491,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a-beige.cgf",0.642,6.2499,4.0899,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",2.1035,-5.504,7.1933,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",-3.6421,-7.0049,7.4857,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",-0.0252,-7.0049,7.4783,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",2.1035,-3.6943,8.2865,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",2.1035,-2.0984,7.1973,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",-5.8965,-3.6973,8.3088,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_shutters_open.cgf",-5.5426,0.772,7.3989,-1.581294,-0.0201867543,-1.72875617,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_60.cgf",2.1035,1.1236,4.4344,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60-beige.cgf",2.1035,-3.0716,4.163,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_stones_small_a.cgf",-4.1893,6.2499,4.5641,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60-beige.cgf",-0.5105,-7.2493,4.4067,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d.cgf",0.2189,-0.6501,3.771,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_wooden_b.cgf",0.2173,-0.9001,7.1754,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_wooden_b.cgf",0.5027,2.1499,4.1663,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_wooden_b.cgf",-0.2712,5.9949,7.1754,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_wooden_b.cgf",-1.9123,2.1304,7.1754,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_25.cgf",-5.895,0.8178,7.4095,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_d-small.cgf",-5.8965,4.1956,8.2584,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_d-small.cgf",2.1035,4.1991,8.2488,1.57079633,0,1.57079633,1,1,1},
})
addBuilding("house_city_3s_arc_a","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_city_3s_arc_a_int.cgf",0,0,4.7926,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_3s_arc_a.cgf",0,0,4.7926,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_3s_arc_a_int_cellar.cgf",0,0,4.7926,0,0,0,1,1,1},
{"objects/characters/assets/doors/lvl3_doors_double_a_right.cgf",-2.4095,14.8132,4.7926,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_3s_arc_a_int_middle.cgf",0,0,4.7926,0,0,0,1,1,1},
{"objects/characters/assets/doors/lvl4_doors_townhouse_j_doorway.cgf",-2.3206,-9.5801,4.8369,0,0,3.14159265,1,1,1},
{"objects/intermediates/elements/oriel_a.cgf",0,-14.9,9.7926,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-2.5763,15.1,15.4034,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",2.5843,15.1,15.4034,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-j_100.cgf",-2.8456,-9.9,4.7885,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_blocks_a_100.cgf",-3.7838,-10.7603,1.2621,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_blocks_a_100.cgf",6.0043,12.6059,1.2475,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_blocks_a_100.cgf",6.0043,12.6059,1.2475,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-2.7738,15.1,11.3913,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",2.7647,15.1,11.3913,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-3.3894,-14.9,11.3913,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",3.3607,-14.9,11.3913,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_100.cgf",-3.5,15.0986,6.3626,1.57079633,0,3.14087706,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-f_100.cgf",-2,10.0001,5.9156,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-f_100.cgf",0.0072,1.1,5.9154,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",3.2506,-9.9,6.0914,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",3.251,15.1,6.0926,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",3.0808,-14.9,14.9926,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",-3.1845,-14.9,14.9926,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-f_60.cgf",-1.1943,-0.4956,10.9177,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-f_60.cgf",-0.0023,7.3,5.9156,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",1,4.0349,5.9156,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-c_60.cgf",1.3002,-2.1,10.9428,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-c_60.cgf",1.3002,6.2009,10.9428,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",1,10.2105,5.9156,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",0.0011,15.1,7.1288,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/niche_shelf-a.cgf",-1.8,3.5459,11.3589,0,1.57079631,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",-2,5.6426,6.2626,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-p_60.cgf",2.1125,-14.3006,18.1653,1.57034944,-6.31999577e-09,3.14156437,1,1,1},
{"objects/intermediates/elements/window_townhouse-p_60.cgf",-2.0697,-14.3006,18.1653,1.57034944,-6.31999577e-09,3.14156437,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-0.0075,-14.2984,21.6879,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-j.cgf",0.0009,-14.9,15.7635,1.57079633,-0,0,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",-0.0523,6.55,14.8234,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",-0.0523,-2.45,14.8234,1.57079633,0,3.14158134,1,1,1},
{"objects/intermediates/elements/niche_candle-a.cgf",5,-0.7119,11.8698,0,1.57079631,0,1,1,1},
{"objects/intermediates/elements/niche_candle-a.cgf",-1,3.6802,6.2826,0,1.57079631,0,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",3.8116,4.9641,6.544,1.57079633,0,0,1,1,1},
})
addBuilding("house_city_3s_arc_b","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/house_city_3s_arc_b_int_top.cgf",0,0,3.6971,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_3s_arc_b.cgf",0,0,3.6971,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_3s_arc_b_int_bottom.cgf",0,0,3.6971,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_3s_arc_b_int.cgf",0,0,3.6971,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_3s_arc_b_part2.cgf",0,-0,3.6971,0,0,0,1,1,1},
{"objects/characters/assets/doors/lvl4_doors_townhouse_j2_doorway.cgf",4.0537,-9.409,3.6971,0,0,3.14159265,1,1,1},
{"objects/characters/assets/doors/lvl3_doors_double_a_right.cgf",4.3179,14.9954,3.6971,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_3s_arc_b_int_cellar.cgf",0,0,3.6971,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_3s_arc_b_part2_int.cgf",0,0,3.6971,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/house_city_3s_arc_b_part2_int_top.cgf",0,0,3.6971,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-j_100.cgf",3.0956,-9.7125,3.6971,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_blocks_a_100.cgf",3.1026,-8.9257,1.2475,1.57081188,0,-0,1,1,1},
{"objects/intermediates/elements/doorway_blocks_a_100.cgf",3.108,11.3889,1.2735,1.57081188,0,-3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_100.cgf",3.2348,15.2875,5.2971,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",3.1074,0.0875,1.3171,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",1.8,4.9388,4.7722,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",1.3043,-2.9818,9.7341,1.57079633,0,-3.141587,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",2.2067,6.7068,9.7341,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",-0.8094,-1.5305,9.7341,1.57079933,-1.000005e-06,1.57079933,1,1,1},
{"objects/intermediates/elements/climbthrough-window_100_a_half-red.cgf",-1.8144,15.2866,4.6873,1.57079633,0,-3.14085161,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_60.cgf",-3.4987,6.6875,5.1596,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_60.cgf",1.7851,8.4253,5.1596,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_halftimber_f.cgf",2.2858,-14.7125,10.9827,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_halftimber_f.cgf",-2.3127,-14.7125,10.9827,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-p_100.cgf",-3.6615,-9.712,4.8325,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-p_100.cgf",-1.3942,-9.7122,4.8325,1.57079633,0,-0.000469518749,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",0.125,11.1589,9.7219,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/niche_candle-a.cgf",-0.8,4.8586,10.5531,0,1.57079631,0,1,1,1},
{"objects/intermediates/elements/niche_candle-a.cgf",-0.0724,0.0875,6.8468,0,1.57079633,0,1,1,1},
{"objects/intermediates/elements/niche_candle-a.cgf",1.2026,12.054,5.6017,0,1.57079631,0,1,1,1},
{"objects/intermediates/elements/niche_candle-a.cgf",1.2026,12.054,5.6017,0,1.57079631,0,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-0.005,15.2875,16.9802,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",3.4718,15.2875,10.5569,1.57079633,0,-3.14159265,1.04089,1.50072,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",1.7719,-14.7125,14.239,1.57079633,0,0,1.00299,1.24458,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-2.3444,15.2875,10.5569,1.57079633,0,-3.14159265,1.05247,1.50072,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",2.8415,15.2875,14.2148,1.57079633,0,-3.14159265,1.04089,1.23809,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-2.836,-14.7125,14.239,1.57079633,0,0,1.04205,1.24458,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-2.9129,15.2875,14.2135,1.57079633,0,-3.14159265,1,1.25047,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",2.8281,-14.7125,14.2375,1.57079633,0,0,1.06625,1.23129,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",2.2536,15.2875,10.5553,1.57079633,0,-3.14159265,1.07,1.51572,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-3.4407,15.2875,10.5553,1.57079633,0,-3.14159265,1,1.51572,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-1.7565,-14.7125,14.2375,1.57079633,0,0,1,1.23129,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",0.0328,6.6879,5.6953,1.57109897,-2.78199819e-08,0.000183847701,1,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-0.0127,-14.7125,20.7599,1.57079633,0,0,1.34084,1.07226,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",1.5573,-14.7125,17.471,1.57079633,0,0,1.51613,1.24358,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-2.3646,15.2875,17.4658,1.57079633,0,3.14159265,1.34084,1.07226,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-1.4979,-14.7125,17.4626,1.57079633,0,0,1.34084,1.27056,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-0.0018,15.2875,20.7599,1.57079633,0,3.14159265,1.34084,1.07226,1},
})
addBuilding("house_semin","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/semin/house_semin.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/window_castle_f_100.cgf",-13.1226,-14.4112,2.3229,1.57079773,-1.65429886e-07,-2.90710252,1,0.85835,0.6144},
{"objects/intermediates/elements/window_castle_f_100.cgf",3.7091,-12.5153,2.0122,1.57079633,0,1.80379715,1,0.85835,0.6144},
{"objects/intermediates/elements/window_castle_f_100.cgf",-7.9661,-20.9097,2.4433,1.57079633,0,0.240198638,1,0.85835,0.6144},
{"objects/intermediates/elements/window_castle_f_100.cgf",4.5332,-16.0063,2.0122,1.57079633,0,1.80379715,1,0.85835,0.6144},
{"objects/intermediates/elements/window_castle_f_100.cgf",2.512,-18.4518,2.0561,1.57079633,0,0.22727779,1,0.85835,0.6144},
{"objects/intermediates/elements/window_castle_f_100.cgf",-4.2506,-20.0334,2.4433,1.57079633,0,0.240198638,1,0.85835,0.6144},
{"objects/intermediates/elements/doorway_plaster_b.cgf",0.1003,-11.2877,1.2145,1.5718427,5.2333028e-07,-2.91232332,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-7.6884,-13.1288,1.2146,1.5718427,5.2333028e-07,-2.91232332,1,1,1},
{"objects/intermediates/elements/doorway_blocks_c.cgf",-0.1989,-11.3787,4.1714,1.5718432,1.35785931e-07,-2.90353072,1,1,1},
{"objects/intermediates/elements/fireplace_castle_a.cgf",2.4475,-17.8433,4.4911,1.57079633,0,-2.91088401,1.10901,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-5.7705,-12.6928,1.648,1.57079633,0,-2.91082435,0.60609,0.74946,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",3.8644,-13.1868,4.5153,1.57079633,0,1.80371851,0.80095,0.80095,1},
{"objects/intermediates/elements/window_townhouse-l_60.cgf",-0.4522,-19.1407,4.6729,1.57079633,0,0.230708646,0.89182,0.89182,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",-9.5939,-19.0761,1.1007,1.57079633,0,1.80510378,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-14.4264,-19.2396,4.7831,1.57079633,0,-1.33990788,0.99991,0.99991,1.00009},
{"objects/intermediates/elements/window_halftimber_a.cgf",4.2802,-15.089,7.8004,1.57079633,0,1.79973189,0.63467,0.61258,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",3.8656,-13.3097,7.8004,1.57079633,0,1.79973189,0.63467,0.61258,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-14.6672,-17.1356,5.3701,1.57075747,-1.56028774,1.79977025,0.72037,0.65311,1},
})
addBuilding("house_vineyard","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/lorec/house_vineyard.cgf",0,0,0.0443,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/lorec/cellar.cgf",0,0,0.0443,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/lorec/vinerack.cgf",-0.0042,0.0002,-0.197,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a.cgf",1.7689,-0.9634,1.1203,1.57079733,9.99156288e-07,-1.56910933,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a.cgf",-0.114,4.1,1.1203,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a.cgf",7.3537,4.1,1.1203,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_blocks_a-frame_60.cgf",7.6003,-4.1,1.7097,1.57079633,-0,0,0.8,0.8,1},
{"objects/intermediates/elements/window_blocks_a-frame_60.cgf",-4.4442,-4.1,1.7097,1.57079633,-0,0,0.8,0.8,1},
{"objects/intermediates/elements/window_blocks_a-frame_60.cgf",9.85,-1.6348,1.7097,1.57079633,0,1.57079633,0.8,0.8,1},
{"objects/intermediates/elements/window_blocks_a-frame_60.cgf",-7.221,-4.1,1.7097,1.57079633,-0,0,0.8,0.8,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",-2.5717,-0.5521,1.6735,1.57453133,-1.18633932e-07,-1.57019733,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",-0.0072,-4.0963,1.6735,1.57453127,-1.11978405e-06,0.000599625528,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",0.5149,-4,5.1352,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",1.9974,-0.003,5.1352,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-3.9331,-4,5.1352,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.1686,4,5.5302,1.57079633,0,-3.14159265,0.84,0.84,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",9.75,-0.0323,5.5302,1.57079633,0,1.57079633,0.84,0.84,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",9.75,2.0526,5.5302,1.57079633,0,1.57079633,0.84,0.84,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",9.75,-2.1172,5.5302,1.57079633,0,1.57079633,0.84,0.84,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",4.5138,-4,5.5302,1.57079633,0,0,0.84,0.84,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-7.3475,-4,5.5302,1.57079633,0,0,0.84,0.84,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-6.0696,4,5.5302,1.57079633,0,-3.14159265,0.84,0.84,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",7.5175,-4,5.5302,1.57079633,0,0,0.84,0.84,1},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",-1.0006,3.4899,3.7345,1.55421448,0,0,1.54,1.54,1.54},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",1.1374,-3.5006,3.7345,1.57079633,0,-3.14159265,1.54,1.54,1.54},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",-3.1195,-3.5,3.7345,1.57079633,0,-3.14159265,1.54,1.54,1.54},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",5.4042,-3.49,3.7345,1.56853265,-0.000639556433,-3.12562386,1.54,1.54,1.54},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",3.2592,3.5521,3.7345,1.57079491,3.98820055e-08,0.0564091478,1.54,1.54,1.54},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",-5.2571,3.5,3.7345,1.57079633,0,0,1.54,1.54,1.54},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",7.5247,3.4979,3.7345,1.57079491,-4.31599986e-09,-0.00610375511,1.54,1.54,1.54},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",-0.9889,-3.5,3.7345,1.57079633,0,-3.14159265,1.5418,1.5418,1.5418},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",-2.5651,0.008,3.4791,1.57079633,0,-1.57079633,1.15,1.04964,1.15},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",9.1717,-0.0048,3.5098,1.57079633,0,-1.51849836,1.15,1.04964,1.15},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",-7.3787,3.5125,3.7345,1.48114082,-0.00278899571,-0.0278020668,1.5418,1.5418,1.5418},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",-3.1323,1.7264,3.7345,1.57079633,0,0,1.60147,1.60147,1.60147},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",1.1294,3.5,3.7345,1.57079633,0,0,1.5418,1.5418,1.5418},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",-1.9667,-0.0048,3.4954,1.57079633,0,1.57079633,1.15,1.04964,1.15},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",-7.3787,-3.5,3.7345,1.57079633,0,-3.14159265,1.5418,1.5418,1.5418},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",-5.2605,-3.5,3.7345,1.57079633,0,-3.14159265,1.5418,1.5418,1.5418},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",-9.2603,-0.0025,3.5098,1.59694121,1.64500008e-07,1.65120586,1.15,1.04964,1.15},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",5.3975,3.5263,3.7345,1.57079633,0,-0.0587237559,1.5418,1.5418,1.5418},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",-3.1323,2.0952,6.8313,1.57079633,0,0,1.54,1.54,1.54},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",7.5247,-3.5242,3.7345,1.54588024,0.00394345527,3.09430065,1.5418,1.5418,1.5418},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",2.3698,-0.0048,3.4995,1.57079633,0,1.57079633,1.15,1.04964,1.15},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",1.783,0.0063,3.4937,1.56207718,-0.000369913734,-1.61319531,1.15,1.04964,1.15},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",3.2629,-3.5,3.7345,1.57079633,0,-3.14159265,1.5418,1.5418,1.5418},
})
addBuilding("hradecka_01_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_01_house.cgf",0,0,0.3726,0,0,0,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",2.472,-15.8086,-0.01,0,0,0,1,1.04408,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",-3.3104,-15.794,-0.01,0,0,0,1,1.04408,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-g.cgf",3.3095,-16.0858,1.317,1.57079633,0,-0.00254275742,1,1.04408,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-g.cgf",-2.564,-16.0858,1.317,1.57079633,0,-0.00254275742,1,1.04408,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",5.9097,-12.2319,2.2936,1.57929437,-9.15680404e-08,1.56705229,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-0.0794,13.785,1.9012,1.57079633,0,3.14149083,1.15054,1.06978,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.427,13.9888,13.1867,1.57079633,0,-0.00618861189,0.63546,0.98791,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",5.6781,11.6353,2.3938,1.57079633,0,-1.56827033,1.24248,1.33419,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.4057,13.9888,9.3124,1.57079633,0,-0.00618861189,0.63546,0.82395,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.0903,13.7901,5.9381,1.57079633,0,-0.00618861189,1.24248,1.33419,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",5.6781,0.0698,2.6156,1.57079633,0,-1.56827033,0.78848,0.81911,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",0.2885,13.9888,9.3194,1.57079633,0,-0.00618861189,0.63546,0.82395,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",5.6781,7.7957,2.3938,1.57079633,0,-1.56827033,1.24248,1.33419,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",5.8804,11.6353,5.962,1.57079633,0,-1.56827033,1.24248,1.33419,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",5.8804,0.0705,5.962,1.57079633,0,-1.56827033,1.24248,1.33419,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",5.8804,-3.7658,5.962,1.57079633,0,-1.56827033,1.24248,1.33419,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",0.2672,13.9888,13.1936,1.57079633,0,-0.00618861189,0.63546,0.98791,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",5.8804,7.7957,5.962,1.57079633,0,-1.56827033,1.24248,1.33419,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",3.7718,13.5308,2.3789,1.57079633,0,-0.00618861189,1.24248,1.33419,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-3.9365,13.7901,5.9381,1.57079633,0,-0.00618861189,1.24248,1.33419,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",3.768,13.7901,5.9381,1.57079633,0,-0.00618861189,1.24248,1.33419,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-3.9347,13.5308,2.3789,1.57079633,0,-0.00618861189,1.24248,1.33419,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",5.6781,-3.7665,2.6156,1.57079633,0,-1.56827033,0.78848,0.81911,1},
{"objects/intermediates/elements/window_timber-g.cgf",5.9112,-13.547,1.7203,1.57079333,-1.00561549e-06,-1.57454133,1.24554,1.24554,1},
{"objects/intermediates/elements/window_timber-g.cgf",5.9112,-10.1025,1.7302,1.57079333,-1.00561549e-06,-1.57454133,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",-2.4881,-16.0667,2.8288,1.57079208,-7.94400094e-09,3.13784781,1.63628,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",5.9112,-13.0031,2.7047,1.57079333,-1.00561549e-06,-1.57454133,1.81777,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",1.9483,-16.0667,2.5877,1.57079208,-7.94400094e-09,3.13784781,0.72482,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",-4.8142,-16.0667,2.3019,1.57079208,-7.94400094e-09,3.13784781,1,1.52792,1},
{"objects/intermediates/elements/window_timber-g.cgf",5.9112,-13.6229,2.4635,1.57079333,-1.00561549e-06,-1.57454133,1,0.90177,1},
{"objects/intermediates/elements/window_timber-g.cgf",-3.5418,-16.0667,2.5877,1.57079208,-7.94400094e-09,3.13784781,1.72828,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",-4.5046,-16.0667,1.2943,1.57079208,-7.94400094e-09,3.13784781,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",1.235,-16.0667,1.2943,1.57079208,-7.94400094e-09,3.13784781,1.44813,1.44813,1},
{"objects/intermediates/elements/window_timber-g.cgf",2.5682,-16.0667,2.8288,1.57079208,-7.94400094e-09,3.13784781,1.88865,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",5.9112,-10.963,2.4601,1.57079333,-1.00561549e-06,-1.57454133,0.91035,1.25787,1},
{"objects/intermediates/elements/window_timber-g.cgf",4.6082,-16.0667,2.5975,1.57079208,-7.94400094e-09,3.13784781,1.32803,1.32803,1},
})
addBuilding("hradecka_03_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_03_house.cgf",0,0,0.0397,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a.cgf",-8.991,10.6326,1.1203,1.57079633,0,-2.41947796,1,1,1},
{"objects/intermediates/elements/window_plaster_a.cgf",-7.0465,12.3453,2.6776,1.57079633,0,-2.41947796,0.43804,0.57929,1},
{"objects/intermediates/elements/window_stones_small_a.cgf",-14.6599,8.9742,3.5615,1.57079633,0,-2.41947796,1,1,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",10.846,-7.6571,7.0256,1.57079633,0,0.716880249,1.30631,0.92044,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",7.1291,-10.8966,7.0313,1.57079633,0,0.716880249,1.30631,0.93835,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",7.4151,0.5092,6.9469,3.14159265,-1.57079633,3.14159265,0.88987,1.07317,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",11.4972,-4.1019,6.9528,3.14159265,-1.57079633,3.14159265,0.89418,1.00237,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",9.0144,-1.2974,6.9529,3.14159265,-1.57079633,3.14159265,0.85894,1.07705,1},
})
addBuilding("hradecka_04_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_04_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a-beige.cgf",-1.6869,11.2066,1.8326,1.52275917,-1.52476025e-07,3.13599216,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",-0.9757,11.033,0.7336,-0.0480367886,-5.28727631e-07,3.13599105,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",3.4896,0.2512,0.5772,0,0,1.56015008,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",3.8922,9.1319,2.4321,1.53139021,7.90135844e-07,1.56002517,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",1.1053,11.1915,2.359,1.53138899,-6.10319609e-08,3.13082269,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",3.8562,5.7898,2.4321,1.53139021,7.90135844e-07,1.56002517,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d-dark.cgf",3.8102,1.0267,1.3046,1.57079433,-4.90799984e-09,1.56588832,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",4.099,5.1292,5.5801,1.57079633,0,1.56349831,0.96232,0.82404,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",3.7895,-2.7687,2.408,1.57079633,0,1.56349831,0.96232,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",1.6028,-8.8166,5.4658,1.57079633,0,-0.00729735894,1,0.85757,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-1.7894,10.8962,5.4658,1.57079633,0,-0.00729735894,1,0.85757,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",4.1279,9.0838,5.5801,1.57079633,0,1.56349831,0.96232,0.82404,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",4.0413,-2.7848,5.5801,1.57079633,0,1.56349831,0.96232,0.82404,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",1.9528,10.88,5.4658,1.57079633,0,-0.00729735894,1,0.85757,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",3.7666,-6.7145,2.408,1.57079633,0,1.56349831,0.93908,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",4.0186,-6.6989,5.5801,1.57079633,0,1.56349831,0.93908,0.82404,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-2.112,-8.7954,2.408,1.57079633,0,-0.00729735894,0.93908,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",1.6002,-8.8166,2.408,1.57079633,0,-0.00729735894,0.96232,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",4.0703,1.1987,5.5801,1.57079633,0,1.56349831,0.96232,0.82404,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-2.112,-8.7954,5.4658,1.57079633,0,-0.00729735894,1,0.85757,1},
})
addBuilding("hradecka_07_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_house_int_middle.cgf",0,0,0,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_house_int_bottom.cgf",0,0,0,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_house_int.cgf",0,0,0,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_window.cgf",5.6399,-13.5351,5.3081,0,0,-1.57079633,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_window.cgf",5.6399,-10.4767,5.3081,0,0,-1.57079633,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_window.cgf",-4.6549,-14.7138,5.3081,0,0,3.14159265,0.99,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_window.cgf",-1.7119,-14.7137,5.3081,0,0,3.14159265,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_window.cgf",0.896,-14.7137,5.3081,0,0,3.14159265,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_window.cgf",3.7908,-14.7137,5.3081,0,0,3.14159265,1,1,1},
{"objects/intermediates/elements/stairs_wooden_400.cgf",-2.5483,0.0868,3.916,0,0,0,1,1.29591,1},
{"objects/intermediates/elements/stairs_wooden_350.cgf",-2.5646,0.0907,0.5012,0,0,0,1,1.29591,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_4.cgf",-4.0383,-4.9847,5.3081,0,0,0,1.04,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_4.cgf",-5.5398,-6.3422,5.3081,0,0,1.56259387,0.99,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_4.cgf",-5.5513,-7.7442,5.3081,0,0,1.56259387,0.99,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_4.cgf",5.6399,-9.3983,5.3081,0,0,-1.57079633,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_4.cgf",-1.8728,-4.9847,5.3081,0,0,0,1.02,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_4.cgf",1.7263,-4.9847,5.3081,0,0,0,1.02,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_4.cgf",5.6399,-7.2897,5.3081,0,0,-1.57079633,0.92,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_4.cgf",-5.5852,-11.9442,5.3081,0,0,1.56259387,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_4.cgf",-5.5286,-4.9526,5.3081,0,0,1.56259387,0.99,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_4.cgf",0.2903,-4.9847,5.3081,0,0,0,1.02,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_4.cgf",5.6631,-4.9847,5.3081,0,0,0,0.95,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_4.cgf",-5.5964,-13.3474,5.3081,0,0,1.56259387,0.99,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_door.cgf",3.3324,-4.9847,5.3081,0,0,0,1.15,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_3.cgf",5.6399,-5.9909,5.3081,0,0,-1.57079633,0.9,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_3.cgf",4.334,-4.9847,5.3081,0,0,0,0.92,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_3.cgf",5.6399,-12.4733,5.3081,0,0,-1.57079633,0.84,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_top_ornaments.cgf",-5.5625,-9.1381,5.3081,0,0,1.56259387,0.985,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_2.cgf",-1.146,-4.9847,5.3081,0,0,0,1.03,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_2.cgf",5.6399,-8.0015,5.3081,0,0,-1.57079633,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_2.cgf",1.9758,-14.7137,5.3081,0,0,3.14159265,1.04,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_2.cgf",4.8633,-14.7137,5.3081,0,0,3.14159265,1.16,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_2.cgf",-3.3135,-4.9847,5.3081,0,0,0,1.02,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_2.cgf",-5.5798,-11.2355,5.3081,0,0,1.56259387,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_2.cgf",-3.5725,-14.7137,5.3081,0,0,3.14159265,1.1,1,1},
{"objects/intermediates/elements/doorway_castle_fancy_c.cgf",-5.8467,-10.2306,4.9858,1.57079633,0,-1.57899835,1.12,1.1235,0.94},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_1.cgf",-0.6406,-14.7137,5.3081,0,0,3.14159265,1.18,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_1.cgf",5.6399,-14.9933,5.3081,0,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_wooden_b.cgf",-4.6418,2.5212,5.0515,1.5707935,9.9999938e-11,7.07106562e-05,1,1,1},
{"objects/intermediates/elements/doorway_wooden_b.cgf",1.9755,0.8254,9.0763,1.5707935,9.9999938e-11,7.07106562e-05,1,1.04,1},
{"objects/intermediates/elements/doorway_wooden_b.cgf",2.5065,-4.9438,5.0515,1.5707935,9.9999938e-11,7.07106562e-05,1,1,1},
{"objects/intermediates/elements/doorway_wooden_b.cgf",-2.8819,-4.7818,1.6593,1.5707935,9.9999938e-11,7.07106562e-05,1,1,1},
{"objects/intermediates/elements/doorway_wooden_b.cgf",2.5065,0.8002,5.0515,1.5707935,9.9999938e-11,7.07106562e-05,1,1,1},
{"objects/intermediates/elements/doorway_wooden_b.cgf",2.6783,-4.7818,1.6593,1.5707935,9.9999938e-11,7.07106562e-05,1,1,1},
{"objects/intermediates/elements/doorway_wooden_b.cgf",-2.7976,8.5136,5.0515,1.57079433,7.00000613e-11,-1.57072633,1,1,1},
{"objects/intermediates/elements/doorway_wooden_b.cgf",2.9515,0.8078,1.6593,1.5707935,9.9999938e-11,7.07106562e-05,1,1,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",5.927,2.3836,5.551,1.57079633,0,1.57079633,1,1.26385,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",-0.0723,10.2925,5.551,1.57079633,0,0,1.05446,1.26385,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",3.3005,10.2925,5.551,1.57079633,0,0,1.06594,1.26385,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",-1.4217,-15.2397,9.4124,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",-4.2671,-15,5.551,1.57079633,0,0,1,1.26385,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",5.927,-10.0884,5.551,1.57079633,0,1.57079633,1,1.26385,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",1.2782,-15,5.551,1.57079633,0,0,1,1.26385,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",5.927,-13.147,5.551,1.57079633,0,1.57079633,1,1.26385,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",5.927,-3.832,5.551,1.57079633,0,1.57079633,1,1.26385,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",-1.3227,-15,5.551,1.57079633,0,0,1,1.26385,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",1.2834,-15.2397,9.4124,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",5.927,5.5091,5.551,1.57079633,0,1.57079633,1,1.26385,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",4.1852,-15,5.551,1.57079633,0,0,1,1.26385,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-2.6854,-14.7849,1.9004,1.57079633,0,0,1,1.327,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",2.498,-14.7849,2.3914,1.57079633,0,0,1.55588,0.83234,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",5.9255,-3.7834,1.8991,1.57079633,0,1.57079633,1,1.30181,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",2.545,10.017,2.3914,1.57079633,0,0,1.55588,0.83234,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-2.6856,10.017,1.8991,1.57079633,0,0,1,1.30181,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-1.2482,10.7706,12.3765,1.57079633,0,0.00222314526,1.17773,0.94711,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",5.9238,-10.0337,1.8906,1.57079733,-1.00111176e-06,1.57302133,1.17773,0.94711,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-4.7877,-14.754,1.8906,1.57079633,0,0.00222314526,1.17773,0.94711,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-1.4428,10.5226,9.3894,1.57079633,0,0.00222314526,1.17773,0.94711,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",1.1242,10.7713,12.3765,1.57079633,0,0.00222314526,1.17773,0.94711,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",5.9245,5.4685,1.8906,1.57079733,-1.00111176e-06,1.57302133,1.17773,0.94711,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",1.2754,10.5233,9.3894,1.57079633,0,0.00222314526,1.17773,0.94711,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-0.8994,-14.754,1.8906,1.57079633,0,0.00222314526,1.17773,0.94711,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-0.9033,-14.754,1.8906,1.57079633,0,0.00222314526,1.17773,0.94711,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",0.7607,-15.4759,12.3765,1.57079633,0,0.00222314526,1.17773,0.94711,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-0.9033,-15.4766,12.3765,1.57079633,0,0.00222314526,1.17773,0.94711,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-4.7916,-14.754,1.8906,1.57079633,0,0.00222314526,1.17773,0.94711,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_07_wood_panel_plain.cgf",-5.6458,-9.8677,4.9561,0,0,1.56259387,0.96,1.14,1.14},
})
addBuilding("hradecka_10_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_10_house_int_bottom.cgf",0,0,0.5497,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_10_house.cgf",0,0,0.5497,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_10_house_int.cgf",0,0,0.5497,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_10_house_int_middle.cgf",0,0,0.5497,0,0,0,1,1,1},
{"objects/intermediates/elements/stairs_350_rustic-a.cgf",-2.2283,6.2036,4.246,0,0,-1.57079633,1,0.89,1},
{"objects/characters/assets/doors/lvl4_doors_double_a_right.cgf",1.9571,-14.6504,0.0779,0,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-k_60.cgf",3.0039,-14.9392,1.8124,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",-6.0009,-3.1414,1.1917,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",1.151,15.2657,1.1917,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/climbthrough-window_60_a.cgf",-6.0009,-10.8837,1.5499,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/climbthrough-window_60_a.cgf",-6.0009,6.1405,1.5499,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/climbthrough-window_60_a.cgf",-6.0009,-6.9513,1.5499,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/climbthrough-window_60_a.cgf",-2.5553,15.2657,1.5499,1.57079633,0,-3.14159265,1,1,1},
{"objects/intermediates/elements/climbthrough-window_60_a.cgf",-2.5553,-14.9392,1.5499,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",0.8145,-2.9439,5.0673,1.57079633,0,-1.57078433,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",0.7728,-2.9812,1.0651,1.57088133,1.002083e-06,-1.57084533,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",-1.7407,-5.4688,1.0651,1.57079208,-5.40000421e-10,-0.000254558541,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",-1.7068,-4.8514,5.0673,1.57079491,-1.51999945e-09,3.13944305,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",-0.2529,1.3671,1.0651,1.57088118,2.15999866e-09,3.14154174,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",0.2442,7.995,5.0673,1.570843,1.32000105e-10,-5.6568565e-06,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",1.3233,4.7565,5.0673,1.57078933,1.000011e-06,-1.57079333,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",-1.9336,7.995,5.0673,1.570843,1.32000105e-10,-5.6568565e-06,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",-0.0814,1.0548,5.0673,1.57372658,-4.21442151e-07,0.00318339944,1,1,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",-2.5304,-15.1742,8.9687,1.57079633,0,0,0.84193,0.8336,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",2.5342,15.5105,8.9687,1.57079633,0,-3.14159265,0.84193,0.8336,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",2.5342,-15.1742,8.9687,1.57079633,0,0,0.84193,0.8336,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",-2.5304,15.5105,8.9687,1.57079633,0,-3.14159265,0.84193,0.8336,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",0.7145,-3.2653,8.586,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-0.4397,8.068,8.586,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-0.4561,-5.2423,8.586,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",0.7145,2.0749,8.586,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",0.7145,11.8507,8.586,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-2.3385,-14.9392,5.6213,1.57079774,0,0,1,1.24642,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-4.6828,-14.9392,5.6213,1.57079774,0,0,1,1.24642,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-6,-10.9708,5.6213,1.57079633,0,-1.57079633,1,1.24642,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-2.3544,15.2657,5.6213,1.57079774,0,-3.14159265,1,1.24642,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",4.7031,-14.9392,5.6213,1.57079774,0,0,1,1.24642,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-6,4.6383,5.6213,1.57079633,0,-1.57079633,1,1.24642,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-6,0.463,5.6213,1.57079633,0,-1.57079633,1,1.24642,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-6,-7.0306,5.6213,1.57079633,0,-1.57079633,1,1.24642,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",2.3508,15.2657,5.6213,1.57079774,0,-3.14159265,1,1.24642,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",2.3508,-14.9392,5.6213,1.57079774,0,0,1,1.24642,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",0.0235,-15.4045,15.9926,1.57079633,0,0,1.05213,0.92321,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-0.0086,-16.1257,8.9988,1.57079633,0,-5.6568525e-06,1,1,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",1.2101,15.7385,12.487,1.57079633,0,-3.14159265,1.05213,0.92321,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-1.1823,15.7385,12.487,1.57079633,0,-3.14159265,1.05213,0.92321,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-0.6257,-15.8721,5.6343,1.57079633,0,-0.785392246,1,1.24557,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",0.0235,15.7385,15.9926,1.57079633,0,-3.14159265,1.05213,0.92321,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-0.0086,-16.1257,5.6343,1.57079633,0,-5.6568525e-06,1,1.24557,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-1.1823,-15.4045,12.487,1.57079633,0,0,1.05213,0.92321,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",0.6308,-15.8683,5.6343,1.57079633,0,0.785394859,1,1.24557,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-0.8994,-15.2121,5.6343,1.57079633,0,-1.57079633,1,1.24557,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",1.2101,-15.4045,12.487,1.57079633,0,0,1.05213,0.92321,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",0.9006,-15.2268,5.6343,1.57079633,0,1.57080833,1,1.24557,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-6,12.1611,5.3556,1.57079633,0,-1.57079633,1,0.69752,1},
})
addBuilding("hradecka_13_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_13_house_part.cgf",0,0,0.1137,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_13_house.cgf",0,0,0.1137,0,0,0,1,1,1},
{"objects/manmade/task_specific_props/construction/cranes/crane_medium_a.cgf",-8.3908,15.2605,11.0695,0,0,-1.69296982,1.2272,1.2272,1.2272},
{"objects/intermediates/elements/window_vlasska-b.cgf",-5.9238,-1.1223,11.2255,1.53881874,6.19131983e-07,1.43638399,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-i_150.cgf",8.6437,-5.7756,0.0673,1.57065164,7.46071156e-07,2.99536291,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-i_150.cgf",6.7288,-13.076,0.0673,1.57065174,1.58999918e-08,-0.136820098,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-15.6379,0.1033,10.7567,1.5705176,1.05449013e-06,-1.78612913,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-16.5128,-4.5161,10.7566,1.5705182,-6.792639e-07,-1.7556986,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-12.0085,2.2849,10.7218,1.57079633,0,2.92395423,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-g_100.cgf",-5.825,-1.0213,3.8461,1.57079633,0,1.40332864,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_150.cgf",9.1374,-5.8093,6.1754,1.57079633,0,2.95934538,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_150.cgf",-6.1368,-2.8225,6.1634,1.57128921,6.28434671e-07,1.39353926,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_150.cgf",12.5476,10.7106,6.1928,1.57079633,0,-0.0272499158,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",-16.7736,-5.2347,15.7668,1.60151431,7.86259595e-08,-1.75186185,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",-15.7377,0.2458,15.7544,1.60151481,1.0939245e-06,-1.78339554,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",-14.2901,-8.9864,15.7153,1.57079633,0,-0.296454193,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",-9.873,1.9949,15.7235,1.60151362,6.24150149e-07,2.92899299,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",7.0656,20.5999,6.1249,1.57079633,0,3.12577876,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",19.9763,15.4615,7.4278,1.57079033,-1.85981806e-07,1.50879243,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",20.0992,17.2698,5.887,1.57079033,-1.85981806e-07,1.50879243,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",19.8704,13.7714,5.8606,1.57079033,-1.85981806e-07,1.50879243,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-1.6981,-4.2674,6.2421,1.57053969,-2.2534782e-07,2.99643629,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",1.0196,-12.2533,6.2421,1.57053969,-2.2534782e-07,-0.145156362,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",6.2856,-13.032,6.2252,1.57070695,6.85259981e-07,-0.143063607,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",-4.0854,-11.5457,6.2252,1.57070695,6.85259981e-07,-0.143063607,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",3.4604,-4.9853,6.2252,1.57070695,6.85259981e-07,2.99852905,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-15.8231,-0.0676,2.714,1.54188024,5.34563865e-07,-1.77529982,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-12.2652,15.1415,8.3877,1.57079633,0,-1.76190306,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",12.2026,-16.6115,7.3324,1.57081911,8.93052824e-07,-0.327055903,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-14.7302,-8.8715,10.2969,1.57079633,0,-0.297049004,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-11.9669,2.2339,5.5076,1.57079633,0,2.98087822,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-7.8177,1.5122,5.5025,1.57079633,0,2.98087822,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",3.9522,-5.0961,2.9332,1.57079633,0,2.98087822,1.57774,1.57774,1.57774},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-16.6083,-4.2092,2.6703,1.56753319,0.00418654893,-1.76628398,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",11.1169,-16.2397,1.7491,1.57414962,3.75299894e-08,-0.334757089,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-8.4265,19.1112,8.3795,1.5304508,5.26440307e-07,-2.94501276,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-12.5633,13.7515,1.7327,1.57079633,0,-1.76190306,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-3.1004,-4.0726,2.9332,1.57079633,0,2.98087822,1.57774,1.57774,1.57774},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-10.7496,-10.1164,10.2974,1.57079633,0,-0.306498587,1,1,1},
{"objects/intermediates/elements/window_glass_c.cgf",16.3678,-9.2746,6.6043,1.57249458,7.66641757e-07,1.26844492,1,1,1},
{"objects/intermediates/elements/window_glass_c.cgf",13.1175,-6.4115,6.6043,1.57079633,0,3.00277512,1,1,1},
{"objects/intermediates/elements/window_glass_c.cgf",15.5405,-12.0693,6.6043,1.57249458,7.66641757e-07,1.26844492,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-5.5395,-0.729,19.484,1.56572896,1.08505162e-06,1.40091059,0.88171,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-16.575,-2.4767,19.466,1.57079633,0,1.38373766,0.78334,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",11.7346,-16.663,11.8046,1.56893334,8.51147589e-07,-0.333127522,1,0.87231,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",9.7558,-13.5961,11.825,1.5669268,-1.36379933e-07,-1.79149633,0.92189,0.858,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-15.2343,-9.1657,19.4617,1.57079633,0,-0.310654912,1.02211,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-7.828,1.933,19.4634,1.55628438,-0.00269603948,-0.18372248,1.02211,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-17.2852,-6.2803,19.466,1.57079633,0,1.41236268,0.78334,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-7.1042,-9.4046,19.4836,1.56572896,1.08505162e-06,1.40091059,0.88171,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-10.3012,-10.7582,19.4686,1.57079633,0,-0.284522509,1.05287,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",14.9527,-15.3096,11.824,1.56714815,-1.29980095e-07,1.25917435,0.94115,0.86737,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-12.7787,2.8927,19.4617,1.57079633,0,-0.176471013,1.02211,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-15.7505,1.5256,19.4801,1.57079633,0,1.35744799,0.82413,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-6.3285,-5.0207,19.4837,1.56572896,1.08505162e-06,1.40091059,0.88171,1,1},
})
addBuilding("hradecka_13_wall","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/hradecka/hradecka_13_wall.cgf",0,0,8.7467,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",20.523,15.4663,10.6002,1.55717078,-0.00255399824,1.47083162,1.58,1.55,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",15.0487,-15.1328,11.6508,1.58263068,-7.31660085e-08,1.31952038,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",16.4569,-10.5266,11.5771,1.54542667,0.00093505703,1.24282242,1.58,1.55,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",20.6973,14.9971,6.6568,1.53237247,-0.00504000151,1.47092578,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",19.3279,2.8088,11.3758,1.55717078,-0.00255399824,1.47083162,1,1,1},
})
addBuilding("huntsman_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/vidlak/huntsman_house.cgf",0,0,2.3858,0,0,0,1,1,1},
{"objects/intermediates/elements/chimney_b.cgf",1.8136,2.4073,5.2645,0,0,0,1,1,1},
{"objects/intermediates/elements/window_roof_a.cgf",2.5746,-2.0603,7.0405,-0.808330177,0.000927002913,-3.12562231,1,1,1},
{"objects/intermediates/elements/doorway_stones_a.cgf",3.2749,3.6246,1.1433,1.53588893,-9.87280225e-08,3.141587,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",6.9279,-1.0752,4.0571,1.57079633,0.0116980655,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",6.9279,1.3215,4.0774,-1.57079633,-0.00931803508,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",4.6054,3.5301,3.9573,-1.58694559,0.00137083261,-0.0122119643,1,1,1},
{"objects/intermediates/elements/doorway_timber_a2.cgf",-0.5014,-3.4693,2.5679,1.56290791,-0.0036814451,-5.477665e-05,1,1,1},
{"objects/intermediates/elements/window_timber_a_big.cgf",-4.3448,3.4518,4.0457,1.57079633,0.000234759378,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_timber_a.cgf",-1.8162,-1.5961,2.6439,1.57079633,0.00617201127,1.57079833,1,1,1},
{"objects/intermediates/elements/doorway_timber_a.cgf",0.93,-1.7499,2.6289,1.57079633,0.00641401008,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_a.cgf",-1.8162,1.6075,2.6439,1.57079633,0.00617201127,1.57079833,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",-0.3555,3.2193,4.5178,1.57079643,-0.0179538892,0.0269285124,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",-6.729,-1.69,4.4682,-1.57079633,0.00487800496,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",2.833,-3.4393,4.5396,-1.5835847,0.0153348854,3.13029058,1,1,1},
{"objects/intermediates/elements/timber_f_decal.cgf",-2.2016,-3.4835,3.5241,-1.52079131,-0.0102001034,-3.05700555,0.98291,0.98291,0.98291},
{"objects/intermediates/elements/timber_f_decal.cgf",-6.9779,3.1796,3.7835,1.57640076,0.0297063303,-1.39390268,0.98291,0.98291,0.98291},
{"objects/intermediates/elements/timber_f_decal.cgf",0.8882,-3.4835,3.5241,-1.52079131,-0.0102001034,-3.05700555,0.98291,0.98291,0.98291},
{"objects/intermediates/elements/timber_f_decal.cgf",1.1068,3.4816,3.5298,-1.56941797,-0.00606737315,0.0849806916,0.98291,0.98291,0.98291},
{"objects/intermediates/elements/timber_f_decal.cgf",6.9656,3.2676,3.6056,-1.56941826,-0.0060670329,-1.74761465,0.98291,0.98291,0.98291},
{"objects/intermediates/elements/timber_f_decal.cgf",1.0949,-3.4911,3.6623,1.52234785,0.00181685496,0.0900048684,0.98291,0.98291,0.98291},
{"objects/intermediates/elements/timber_f_decal.cgf",0.8974,3.4815,3.6623,1.5721746,0.00606660318,3.12599783,0.98292,0.98292,0.98292},
{"objects/intermediates/elements/timber_f_decal.cgf",6.941,-3.2416,3.7863,1.57217639,0.00606685038,1.74761448,0.98291,0.98291,0.98291},
{"objects/intermediates/elements/timber_f_decal.cgf",-1.8932,3.36,3.5298,-1.55376902,-0.00739875085,0.0848756101,0.98291,0.98291,0.98291},
{"objects/intermediates/elements/timber_f_decal.cgf",-6.6506,-3.4708,3.48,1.56954867,0.0368750038,-0.0850389576,0.98291,0.98291,0.98291},
{"objects/intermediates/elements/timber_f_decal.cgf",6.6742,-3.5128,3.5203,-1.57183259,-0.00586137742,-3.05659768,0.98292,0.98292,0.98292},
{"objects/intermediates/elements/timber_f_decal.cgf",6.7038,3.5241,3.6307,1.57213817,0.00649330164,3.05661208,0.98291,0.98291,0.98291},
{"objects/intermediates/elements/timber_f_decal.cgf",-1.995,-3.4911,3.6623,1.52234785,0.00181685496,0.0900048684,0.98291,0.98291,0.98291},
{"objects/intermediates/elements/timber_f_decal.cgf",-2.0894,3.4917,3.6623,1.56475409,0.00543457297,-3.14028253,0.98291,0.98291,0.98291},
{"objects/intermediates/elements/timber_f_decal.cgf",-6.7255,3.4643,3.5298,-1.56941797,-0.00606737315,0.0849806916,0.98291,0.98291,0.98291},
{"objects/intermediates/elements/timber_f_decal.cgf",-6.9178,-3.2412,3.4524,-1.56941892,-0.00606566508,1.69895748,0.98291,0.98291,0.98291},
})
addBuilding("huntsman_house_stable","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/vidlak/huntsman_stable_roof.cgf",0,0,0,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/vidlak/huntsman_stable.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-2.2487,-6.7784,0.0943,1.57460394,-0.000435340266,-1.56431613,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-2.2381,-8.7236,0.0814,1.57467685,0.0106315493,-1.56431559,1,1,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",-6.5946,-6.7359,1.7079,-1.57530833,-0.000941628482,-1.57506222,0.998,0.998,0.998},
{"objects/intermediates/elements/hole_timber_f_small.cgf",-5.097,-11.9237,0.9906,1.57079683,-0.0131240166,0.003586521,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",-1.9924,-4.6442,1.4137,1.57079506,-0.0130925302,1.55479781,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",-6.8391,-4.5642,1.1535,1.57088228,-0.0254525563,-1.57503577,1,1,1},
})
addBuilding("kitchen","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/nebakov/kitchen.cgf",0,0,6.6137,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-10.8409,-1.8495,0.1337,1.57079633,0,1.56101629,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-16.8335,2.7358,0.0223,1.57079633,0,-3.10665981,1,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",-19.8505,-1.1957,1.6448,1.57079633,0,-1.54732978,0.8758,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",-19.9153,0.9318,1.6448,1.57079633,0,-1.54732978,0.8758,1,1},
{"objects/intermediates/elements/window_timber_f_big.cgf",-14.9808,2.7987,1.543,1.57079633,0,-3.10621001,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-11.0166,-2.2594,3.6687,1.57079833,8.52399856e-09,-1.57932035,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-14.1684,1.0112,3.6333,1.57079533,-1.00069452e-06,-1.57218533,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-11.5922,3.0668,3.6333,1.57079633,0,-3.10665981,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-20.083,-0.1563,3.9463,1.57079633,0,-1.54732978,0.66383,0.60343,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-17.6045,2.8607,4.0203,1.57079774,-3.44339655e-08,-3.09289084,0.69785,0.65849,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-15.4564,2.9238,4.0203,1.57079774,-2.47000296e-08,-3.10665978,0.65849,0.65849,1},
})
addBuilding("konsky_trh_04_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/konsky_trh/konsky_trh_04_house.cgf",0,0,0.2421,0,0,0,1,1,1},
{"objects/intermediates/elements/window_plaster_a-prison_100.cgf",-1.0127,-8.1799,1.5593,1.58372713,-7.38079978e-07,-0.157539841,1,1,1},
{"objects/intermediates/elements/window_plaster_a-prison_100.cgf",-3.8433,-5.5198,1.5583,1.58372668,1.21791984e-07,-1.58349868,1,1,1},
{"objects/intermediates/elements/window_plaster_a-prison_100.cgf",-3.8433,-2.5759,1.573,1.58372668,1.21791984e-07,-1.58349868,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a-beige.cgf",2.2766,-8.751,1.1251,1.56295777,-1.52005809e-07,-0.192661934,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_shutters_closed.cgf",-1.9151,9.2686,5.0877,1.57079633,0,-0.0153585088,1.05,0.945,1.05},
{"objects/intermediates/elements/window_townhouse-l_shutters_closed.cgf",-3.8151,4.4404,5.0735,1.57079633,0,1.55543818,1.05,0.9975,1.05},
{"objects/intermediates/elements/window_townhouse-l_shutters_closed.cgf",-3.6089,7.5955,1.6752,1.57079633,0,1.55543818,1.05,0.9975,1.05},
{"objects/intermediates/elements/window_townhouse-l_shutters_closed.cgf",1.9864,8.9761,1.68,1.57079633,0,-0.0153585088,1.134,1.0206,1.134},
{"objects/intermediates/elements/window_townhouse-l_shutters_closed.cgf",-3.7922,7.7278,5.0735,1.57079633,0,1.55543818,1.05,0.9975,1.05},
{"objects/intermediates/elements/window_townhouse-l_shutters_closed.cgf",2.1926,-8.6575,5.044,1.57079633,0,2.98660672,1.008,0.9576,1.008},
{"objects/intermediates/elements/window_townhouse-l_shutters_closed.cgf",-3.7933,-5.8342,5.044,1.57079633,0,1.57289033,1.008,0.9576,1.008},
{"objects/intermediates/elements/window_townhouse-l_shutters_closed.cgf",-3.6118,4.2998,1.6752,1.57079633,0,1.55543818,1.05,0.9975,1.05},
{"objects/intermediates/elements/window_townhouse-l_shutters_closed.cgf",-1.7624,9.1089,1.68,1.57079633,0,-0.0153585088,1.134,1.0206,1.134},
{"objects/intermediates/elements/window_townhouse-l_shutters_closed.cgf",-1.6999,-7.9819,5.044,1.57079633,0,2.98660672,1.008,0.9576,1.008},
{"objects/intermediates/elements/window_townhouse-l_shutters_closed.cgf",-3.8046,1.1765,5.0852,1.57079633,0,1.57289033,1.008,0.9576,1.008},
{"objects/intermediates/elements/window_townhouse-l_shutters_closed.cgf",-3.7858,-2.1987,5.0852,1.57079633,0,1.57289033,1.008,0.9576,1.008},
{"objects/intermediates/elements/window_townhouse-l_shutters_closed.cgf",1.9528,9.147,5.0877,1.57079633,0,-0.0153585088,1.092,0.9828,1.092},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-3.8206,1.1028,1.1047,1.57045232,1.63456069e-07,-1.55821824,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-3.9891,4.3842,5.0628,-1.57120733,-4.77001684e-07,1.57334133,0.9249,1.07321,1.00006},
{"objects/intermediates/elements/window_halftimber_a.cgf",-1.6933,-8.1703,5.0731,1.57038339,4.67220222e-08,-0.164349686,0.95092,1.0802,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-3.8128,7.547,1.6556,1.57038432,-5.54919481e-08,-1.58077436,0.95233,1.07321,1.00011},
{"objects/intermediates/elements/window_halftimber_a.cgf",-3.9938,1.1673,5.0924,1.5703833,-1.21089929e-07,-1.54717078,0.88421,1.01694,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-3.9752,-2.2451,5.0731,-1.57120736,-1.48413945e-07,1.59440387,0.95092,1.0802,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-3.8186,4.2744,1.6469,-1.57120733,-4.77001684e-07,1.57334133,0.9249,1.12062,1.00006},
{"objects/intermediates/elements/window_halftimber_a.cgf",-1.7962,9.3118,1.6658,-1.57120787,-1.2722411e-07,-0.00749111013,1.02016,1.05566,1.00006},
{"objects/intermediates/elements/window_halftimber_a.cgf",-1.9496,9.4627,5.0628,-1.57120787,-1.2722411e-07,-0.00749111013,0.91807,1.07321,1.00006},
{"objects/intermediates/elements/window_halftimber_a.cgf",-3.9938,7.6965,5.0628,1.57038431,8.98552543e-07,-1.54701776,0.95233,1.07321,1.00011},
{"objects/intermediates/elements/window_halftimber_a.cgf",-3.9752,-5.8642,5.0731,1.5703853,-1.48413945e-07,-1.54718878,0.95092,1.0802,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",2.1856,-8.837,5.0731,-1.57120814,0.00581121908,2.97048143,0.88163,1.0802,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",1.9316,9.1821,1.6457,1.57038475,6.43669651e-07,3.11723081,1.10354,1.07321,1.00011},
{"objects/intermediates/elements/window_halftimber_a.cgf",1.921,9.3325,5.0628,1.57038475,6.43669651e-07,3.11723081,1.04529,1.07321,1.00011},
})
addBuilding("konsky_trh_05_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/konsky_trh/konsky_trh_05_house.cgf",0,0,0.9737,0,0,0,1,1,1},
{"objects/intermediates/elements/window_plaster_a-prison_100.cgf",3.0449,15.9278,4.2324,1.56858166,-3.37815768e-07,3.13617904,1,1,1},
{"objects/intermediates/elements/window_plaster_a-prison_100.cgf",-2.655,15.9372,4.247,1.56858166,-3.37815768e-07,3.13617904,1,1,1},
{"objects/intermediates/elements/window_plaster_a-prison_100.cgf",6.1243,7.8065,4.2475,1.56858126,-9.89691816e-07,1.55455314,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",3.5082,-9.6772,2.9144,1.56695511,-2.26240303e-07,-0.0207356224,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",6.149,-4.9862,2.9144,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_blocks_a.cgf",-3.4506,-9.6539,1.2506,1.56561598,-6.13477691e-07,0.0106830548,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-h_100.cgf",6.1483,11.4315,2.0966,1.56652428,3.6063226e-07,1.58032839,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_shutters_closed.cgf",5.971,-7.7334,6.0968,1.57079633,0,-1.55124801,1.05,1.1907,1.05},
{"objects/intermediates/elements/window_townhouse-l_shutters_closed.cgf",1.9154,-9.5391,6.1262,1.57079633,0,3.12623414,1.05,1.1907,1.05},
{"objects/intermediates/elements/window_townhouse-l_shutters_closed.cgf",-2.7094,-9.5388,6.1262,1.57079633,0,3.12623414,1.05,1.1907,1.05},
{"objects/intermediates/elements/window_townhouse-l_shutters_closed.cgf",5.9907,-3.1003,6.0968,1.57079633,0,-1.55124801,1.05,1.1907,1.05},
{"objects/intermediates/elements/window_townhouse-l_shutters_closed.cgf",3.0402,-9.5234,6.1262,-1.57079524,-0.0174535376,-0.0153576905,1.05,1.1907,1.05},
{"objects/intermediates/elements/window_townhouse-l_shutters_closed.cgf",-1.6096,-9.5183,6.1262,-1.57079524,-0.0174535376,-0.0153576905,1.05,1.1907,1.05},
{"objects/intermediates/elements/window_townhouse-l_shutters_closed.cgf",6.0001,-1.948,6.1213,-1.58824907,-2.30200203e-08,1.55543758,1.05,1.1907,1.05},
{"objects/intermediates/elements/window_townhouse-l_shutters_closed.cgf",5.9866,3.666,6.1421,-1.58824907,-2.30200203e-08,1.55543758,1.2495,1.1907,1.05},
{"objects/intermediates/elements/window_townhouse-l_shutters_closed.cgf",5.9786,-6.6416,6.1213,-1.58824907,-2.30200203e-08,1.55543758,1.05,1.1907,1.05},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",0.5689,-9.65,1.9099,1.57649033,5.42347988e-07,-0.0230409686,1,1,1},
{"objects/intermediates/elements/window_halftimber_f.cgf",-2.172,-9.715,6.6849,1.57050217,-6.239996e-09,-4.24263928e-05,0.98735,0.87501,1},
{"objects/intermediates/elements/window_halftimber_f.cgf",6.162,-7.1868,6.6849,1.57050233,-6.17399987e-09,1.57075433,0.98735,0.87501,1},
{"objects/intermediates/elements/window_halftimber_f.cgf",6.1755,-2.5222,6.6849,1.57050233,-6.17399987e-09,1.57075433,1.01105,0.87501,1},
{"objects/intermediates/elements/window_halftimber_f.cgf",2.4762,-9.715,6.6849,1.57050217,-6.239996e-09,-4.24263928e-05,0.98735,0.87501,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",1.3828,-9.8846,9.8174,1.57049368,-6.09187948e-07,-0.0133714883,0.8337,0.92296,0.99999},
{"objects/intermediates/elements/window_halftimber_a.cgf",-1.1822,-9.8794,9.8174,1.57049368,-6.09187948e-07,-0.0133714883,0.87266,0.92296,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",6.1676,3.6368,6.1292,0,1.57079633,0,1.39852,1.13043,1.11564},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-2.7108,-9.6256,3.6294,1.54647943,7.96609825e-05,-0.0182247008,1,1.28705,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",6.137,2.1971,3.6294,1.57176333,-5.03943817e-07,1.57804334,1,1.28705,1},
})
addBuilding("konsky_trh_06_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/konsky_trh/konsky_trh_06_house.cgf",0,0,0.1393,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-3.5995,-6.5644,5.6761,1.57081471,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-6.0929,2.884,5.6698,1.57077233,-4.80001594e-11,-1.57080033,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",0.0199,-6.5644,5.6761,1.56591021,-1.38200067e-08,-5.65683874e-06,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",3.579,-6.5644,5.6761,1.5708034,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-6.0929,-2.1353,5.6698,1.57078233,1.39999679e-11,-1.57079433,1,1,1},
{"objects/intermediates/elements/window_townhouse-a_60.cgf",-2.239,-6.5958,1.3317,1.57518039,-3.96900049e-08,0.00066326772,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-h_60.cgf",-6.1129,13.8408,1.6391,1.54495848,-4.04683953e-07,-1.56440278,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-f_60.cgf",3.1129,-6.5943,1.2393,1.57847411,8.15380046e-08,-0.000758023782,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-f_60.cgf",2.7027,18.4636,1.2393,1.55070141,-5.12365554e-07,-3.13840626,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-6.0929,4.4419,2.5544,1.57078033,-1.28000055e-10,-1.57081233,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-6.0929,-1.6891,2.5544,1.57077533,-1.000095e-06,-1.57080533,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-3.0809,18.4655,1.7558,1.5509291,-2.75359894e-08,-3.13817857,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",6.1371,2.5341,5.8377,1.57078933,-9.99997e-07,1.57079733,1,1,1},
})
addBuilding("kostelni_02_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/kostelni/kostelni_02_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/chimney_b.cgf",-15.3315,-11.0872,13.6578,0,0,1.55334329,1,1,1},
{"objects/intermediates/elements/chimney_b.cgf",-15.3169,-5.832,13.8012,0,0,1.55334329,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors.cgf",-9.8877,-0.0051,4.7991,-3.11126887e-05,4.39999727e-10,1.57082461,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors.cgf",-7.9769,-0.6692,0.6304,-3.11126887e-05,4.39999727e-10,1.57082461,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_100.cgf",-7.6615,-1.1717,2.1503,1.57076433,4.48000081e-10,1.57082433,1,1,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-19.368,-7.3553,6.1737,1.57079333,-1.00307595e-06,-1.57284733,0.62996,0.66034,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-11.7233,-18.1758,6.1747,1.57079208,-2.86800097e-09,-0.0013519885,0.62996,0.66034,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-12.8742,1.6727,6.1822,1.57079208,-4.34999889e-09,3.13954204,0.62996,0.66034,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-19.368,-13.9305,6.1737,1.57079333,-1.00307595e-06,-1.57284733,0.62996,0.66034,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-9.5516,-7.3589,6.1925,1.57079233,1.20799992e-09,1.57140033,0.62996,0.66034,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-19.368,-1.7331,6.1748,1.57079333,-1.00307595e-06,-1.57284733,0.62996,0.66034,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-9.5591,-13.8955,6.1785,1.57079233,1.20799992e-09,1.57140033,0.62996,0.66034,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-16.1077,-18.1671,6.1636,1.57079208,-4.34999889e-09,-0.00205060976,0.62996,0.66034,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-16.106,1.6727,6.1822,1.57079208,-4.34999889e-09,3.13954204,0.62996,0.66034,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-9.5591,-14.8481,6.1785,1.57079233,1.20799992e-09,1.57140033,0.62996,0.66034,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-9.4244,-9.8055,3.1142,1.56686832,-1.42051989e-07,1.57174233,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-19.4748,-11.3734,3.0594,1.56686832,-1.42051989e-07,-1.56985032,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-19.4709,-2.7272,3.0594,1.56686832,-1.42051989e-07,-1.56985032,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-9.4492,-0.6191,5.948,1.57080033,5.85199933e-09,1.56787033,1,1,1.44648},
{"objects/intermediates/elements/window_halftimber_b.cgf",-11.8322,-10.6945,12.8429,1.57079433,-1.3539993e-09,1.56944233,0.75948,0.75288,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-11.7968,-5.3976,12.8429,1.57079433,-1.3539993e-09,1.56944233,0.75948,0.75288,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-14.4529,-17.6615,9.504,1.57079491,-9.56000324e-10,-0.0013519885,0.75948,0.75288,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-18.8328,-13.0412,9.504,1.57079333,9.97970541e-07,-1.57214933,0.75948,0.75288,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-10.0204,-8.1407,9.504,1.57079433,-1.3539993e-09,1.56944233,0.75948,0.75288,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-10.0204,-13.4402,9.504,1.57079433,-1.3539993e-09,1.56944233,0.75948,0.75288,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-14.4529,-16.296,12.7524,1.57079491,-9.56000324e-10,-0.0013519885,0.75948,0.75288,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-17.0631,-5.7042,12.8429,1.57079333,9.97970541e-07,-1.57214933,0.75948,0.75288,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-14.4377,-0.2569,12.8104,1.57079491,-9.56000324e-10,3.14024067,0.75948,0.75288,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-14.4377,1.2348,9.504,1.57079491,-9.56000324e-10,3.14024067,0.75948,0.75288,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-18.8996,-2.9626,9.504,1.57079433,1.57759967e-08,-1.55502016,0.75948,0.75288,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-18.8748,-8.258,9.504,1.57079333,9.97970541e-07,-1.57214933,0.75948,0.75288,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-10.0205,-3.3575,9.504,1.57079433,-1.3539993e-09,1.56944233,0.75948,0.75288,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-17.0565,-11.0011,12.8429,1.57079333,9.97970541e-07,-1.57214933,0.75948,0.75288,1},
})
addBuilding("kupecka_01_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/kupecka/kupecka_01_house.cgf",0,0,0.549,0,0,0,1,1,1},
{"objects/intermediates/elements/chimney_b.cgf",-3.0933,0.3109,10.5754,-0.0659229867,-0.0306725963,1.5548527,1.16447,1.16447,1.34277},
{"objects/intermediates/elements/window_roof_a.cgf",3.2618,14.0515,10.9519,-0.951072745,-0.00266562686,-1.49750339,1,1,1},
{"objects/intermediates/elements/window_roof_a.cgf",3.6259,2.5513,12.124,-0.905877125,-0.00266632454,-1.49750192,1,1,1},
{"objects/intermediates/elements/window_roof_a.cgf",4.0531,-3.7013,12.102,-0.913707913,0.0103280316,-1.51676099,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-0.6142,-10.2564,6.2354,1.57079633,0,0.179472459,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",6.4476,-6.1118,6.2361,1.57079735,9.73144378e-07,1.62381155,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",6.0701,0.0505,6.2361,1.5707953,-9.73144378e-07,1.62381155,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-3.7508,-10.8255,6.2354,1.57079492,1.2673606e-07,0.179472586,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",5.8062,3.8876,6.2361,1.57079633,0,1.64029034,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_60.cgf",5.8228,3.7306,1.6926,1.55333599,-5.9756567e-07,1.61918588,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_60.cgf",1.5845,19.6146,1.5045,1.49394076,1.18434398e-06,3.13135317,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",5.0375,14.5153,1.9599,1.5707973,-1.0222142e-06,1.61573311,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",1.1744,-13.0896,6.5976,1.57079721,-1.10222799e-06,-1.35420019,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",5.3949,8.9434,1.9599,1.57079833,-7.02360242e-08,1.64104678,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-2.1396,19.3275,1.9599,1.50381668,0.00236613473,-3.10632743,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",7.2867,-12.0087,6.5451,1.57079831,-2.18801868e-07,1.79003709,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-1.128,-5.8218,1.5289,1.57079774,-2.97399925e-08,0.0420618066,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",4.3942,-5.5021,1.5289,1.57079774,-2.97399925e-08,0.0420618066,1,1,1},
})
addBuilding("kupecka_02_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/kupecka/kupecka_02_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",3.1214,17.5112,7.5629,1.56027594,-8.63315776e-07,3.13900885,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-3.7499,-12.5025,7.494,1.5707935,-8.47999399e-10,-0.000599626347,0.87051,0.87051,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",3.1089,-12.5025,7.494,1.5707935,-8.47999399e-10,-0.000599626347,0.87051,0.87051,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-0.2584,-12.5025,7.494,1.5707935,-8.47999399e-10,-0.000599626347,0.87051,0.87051,1},
{"objects/intermediates/elements/outhouse_castle_a_60.cgf",-3.5164,17.5213,7.9408,1.54696468,4.48085633e-07,3.13379693,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-k_100.cgf",-3.4649,17.6989,2.4594,1.51970136,0.000669922229,-3.12849706,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",-3.7278,-7.7243,2.4594,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",-0.34,-12.5171,10.9504,1.57079774,-7.74000384e-10,0.00109460162,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",2.9026,-12.5171,10.9504,1.57079774,-7.74000384e-10,0.00109460162,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",-3.5005,-12.5171,10.9504,1.57079774,-7.74000384e-10,0.00109460162,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",-0.3476,17.5443,11.2062,1.56456384,1.23605475e-06,3.13518198,0.75357,0.75357,1},
{"objects/intermediates/elements/window_stones_d.cgf",2.869,17.5203,11.2062,1.56456384,1.23605475e-06,3.13518198,0.75357,0.75357,1},
{"objects/intermediates/elements/window_stones_d.cgf",-3.4545,17.5204,11.2055,1.57537134,6.07199261e-09,-3.13417649,0.75357,0.75357,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",2.2332,-12.4851,14.8306,1.57180183,-3.04308137e-07,0.000605283474,1,1.08253,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",2.1463,17.7098,2.8226,1.52104072,-2.14246138e-07,3.08148213,1,1.08253,1.82173},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",0.2433,-7.7206,2.822,1.57180183,-3.04308137e-07,0.000605283474,1,1.08253,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-2.71,-12.4783,14.8306,1.57180183,-3.04308137e-07,0.000605283474,1,1.08253,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",3.438,-7.7206,2.822,1.57180183,-3.04308137e-07,0.000605283474,1,1.08253,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-0.2019,-12.4851,18.2793,1.57180183,-3.04308137e-07,0.000605283474,1,1.08253,1},
})
addBuilding("kupecka_04_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/kupecka/kupecka_04_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",-0.3358,-9.2903,2.1044,1.57079774,-7.74000384e-10,0.00109460162,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",-0.6766,11.0006,6.0268,1.57079774,-7.76000384e-10,-3.14049522,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",-3.7294,-9.2924,2.1044,1.57079774,-7.74000384e-10,0.00109460162,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-c_60.cgf",-4.6937,10.9678,5.9777,1.5708034,2.34300265e-08,3.13496563,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-c_60.cgf",-6.0251,4.8564,1.9809,1.57080333,-9.7680002e-07,-1.57742334,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_60.cgf",3.8319,-9.2583,2.1604,1.57082461,9.11999341e-09,-0.000644881162,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",-5.946,-2.9982,7.6126,1.57180133,4.40633571e-07,-1.57764334,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",-6.0043,-9.9661,7.5745,1.57219833,6.53262322e-07,-1.57743434,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",3.4721,-14.0933,7.9549,1.5707935,-8.51999395e-10,-0.000602454773,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",-3.557,-14.0895,7.665,1.5707935,-8.51999395e-10,-0.000602454773,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",2.5809,10.9757,10.7294,1.57180042,-3.03879708e-07,-3.14098737,1,1.23063,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-2.0471,10.9825,10.7294,1.57180042,-3.03879708e-07,-3.14098737,1,1.23063,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-5.9458,6.6916,11.409,1.57180033,-4.6187969e-07,-1.57784434,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.5205,11.0617,14.7743,-1.57078926,-2.80000222e-10,7.91959909e-05,0.88243,1.20679,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",0.3775,11.0617,14.7743,-1.57078926,-2.80000222e-10,7.91959909e-05,0.88243,1.20679,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-6.0645,-5.9586,11.3358,1.57080233,-2.33999931e-10,-1.57071833,1.19569,1.34828,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-6.0645,-0.6448,11.3358,1.57080233,-2.33999931e-10,-1.57071833,1.19569,1.34828,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-6.0645,-11.3098,11.3358,1.57080233,-2.33999931e-10,-1.57071833,1.19569,1.34828,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-2.9809,-14.0972,11.3358,1.5708034,-2.80000222e-10,7.91959909e-05,1.19569,1.34828,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.0507,-14.1346,18.06,0,1.57079633,0,1.13656,0.78851,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",2.9222,-14.0972,11.3358,1.5708034,-2.80000222e-10,7.91959909e-05,1.19569,1.34828,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.0507,11.0663,18.06,0,1.57079633,0,1.13656,0.78851,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-0.9217,-14.5046,11.5524,1.57080334,-9.19858123e-07,-1.59367583,1.1478,1.58204,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",0.5347,-15.1526,11.5524,1.57080394,7.56540064e-08,0.741144713,1.1478,1.58204,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",0.5677,-14.5446,11.5524,1.57080432,1.70831992e-07,-1.61350757,1.23269,1.58204,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-0.6805,-15.1046,11.5524,1.57080394,2.24768032e-07,-0.8200483,1.1478,1.58204,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-0.0754,-15.3805,11.5524,1.5708034,1.07040079e-07,-0.0302766514,1.1478,1.58204,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/kupecka/wallpainting_kupecka04.cgf",0,0,0,0,0,0,1,1,1},
})
addBuilding("kupecka_05_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/kupecka/kupecka_05_house.cgf",0,0,0.2691,0,0,-0.174135929,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-g_100.cgf",-1.4269,6.295,1.3116,1.57079633,0,-0.259343494,1,1,1},
{"objects/intermediates/elements/window_townhouse-g_60.cgf",0.4749,-0.124,13.7014,1.57079774,1.23634001e-07,-0.175068364,0.84758,0.84758,1},
{"objects/intermediates/elements/window_townhouse-g_60.cgf",-3.7764,0.6488,13.7014,1.57079774,1.23634001e-07,-0.175068364,0.85403,0.85403,1},
{"objects/intermediates/elements/window_townhouse-g_60.cgf",6.6578,3.3627,10.2502,1.57079832,1.74844128e-07,1.39572878,0.84758,0.84758,1},
{"objects/intermediates/elements/window_townhouse-p_60.cgf",4.6186,9.3322,13.6648,1.57079633,0,2.96530909,1,1,1},
{"objects/intermediates/elements/window_townhouse-p_60.cgf",6.3197,1.5743,13.6648,1.57079723,1.08414502e-06,1.39451324,1,1,1},
{"objects/intermediates/elements/window_townhouse-p_60.cgf",7.0748,5.8134,13.6648,1.57079723,1.08414502e-06,1.39451324,1,1,1},
{"objects/intermediates/elements/window_townhouse-p_60.cgf",-1.1393,10.3579,13.6648,1.57079633,0,2.96530909,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",3.5762,29.807,2.3596,1.57079633,0,2.96576336,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",7.7451,29.0663,2.3596,1.57079633,0,2.96576336,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",0.4416,-0.0959,6.1718,1.57079633,0,-0.175832108,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",7.3046,7.0785,6.4827,1.57079633,0,1.39496592,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-3.4328,0.5925,6.133,1.57079633,0,-0.175832108,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",5.0739,9.2681,6.4673,1.57079633,0,2.96576336,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",7.3046,7.0785,9.9203,1.57079633,0,1.39496592,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",1.2209,9.9527,6.4673,1.57079633,0,2.96576336,1,1,1},
{"objects/intermediates/elements/drip_fancy_6m.cgf",-4.79,8.6272,12.8194,0,0,-1.74655187,1.48,1.48,1.48},
{"objects/intermediates/elements/window_halftimber_a.cgf",5.9591,17.1409,6.4916,1.57079633,0,-0.176454109,1.23225,1.23225,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-1.2484,27.5024,10.2067,1.57079633,0,-1.74725107,1.23225,1.23225,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",8.0902,28.9977,10.2067,1.57079633,0,2.96513854,1.23225,1.23225,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",10.7336,25.4169,6.4916,1.57079633,0,1.39434158,1.23225,1.23225,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",2.3192,30.0267,10.2067,1.57079633,0,2.96513854,1.23225,1.23225,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",8.0902,28.9977,6.4843,1.57079633,0,2.96513854,1.23225,1.23225,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",10.7336,25.4169,10.2067,1.57079633,0,1.39434158,1.23225,1.23225,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",0.2079,18.1664,10.2067,1.57079633,0,-0.176454109,1.23225,1.23225,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",0.2079,18.1664,6.4916,1.57079633,0,-0.176454109,1.23225,1.23225,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",2.3192,30.0267,6.4843,1.57079633,0,2.96513854,1.23225,1.23225,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",9.712,19.6872,6.4916,1.57079633,0,1.39434158,1.23225,1.23225,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",9.712,19.6872,10.2067,1.57079633,0,1.39434158,1.23225,1.23225,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",5.9591,17.1409,10.2067,1.57079633,0,-0.176454109,1.23225,1.23225,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-1.2484,27.5024,6.4843,1.57079633,0,-1.74725107,1.23225,1.23225,1},
})
addBuilding("kupecka_06_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/kupecka/kupecka_06_house.cgf",0,0,1.1371,0,0,0,1,1,1},
{"objects/intermediates/elements/oriel_a.cgf",-0.0173,0.0688,5.2066,1.57079633,0,-0.141372174,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",3.561,-0.4268,10.1535,1.57051844,7.90776692e-07,-0.136923674,0.79801,0.79801,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",-1.8159,23.5967,10.1535,1.57051844,7.45080728e-07,3.0043401,0.79747,0.79747,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",-3.627,0.5442,10.1535,1.57051844,7.90776692e-07,-0.136923674,0.80387,0.80387,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",3.4639,5.5851,1.5424,1.57051914,-3.92000075e-07,-0.00282842831,0.79801,0.79801,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",4.167,22.7482,1.3205,1.57051844,7.45080728e-07,3.0043401,1,1,1},
{"objects/intermediates/elements/doorway_blocks_c.cgf",6.7807,22.3648,10.0727,1.57079633,0,3.00269854,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",-3.4328,0.5349,6.7989,1.57029031,-6.14291456e-07,-0.136679741,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",-1.7224,23.565,6.7989,1.57029031,1.17299921e-07,3.0078045,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",3.4837,-0.4329,6.7989,1.57029031,-6.14291456e-07,-0.136679741,1,1,1},
{"objects/intermediates/elements/gate_blocks_a.cgf",-3.1822,5.8,0.5039,1.57079626,0.000173971138,-0.0333359506,1.11937,1.11937,1},
{"objects/intermediates/elements/gate_blocks_a.cgf",-2.395,23.6475,0.1567,1.57079633,0,3.00269854,1.11937,1.11937,1},
})
addBuilding("kupecka_08_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/kupecka/kupecka_08_house.cgf",0,0,0.0146,0,0,0,1,1,1},
{"objects/intermediates/elements/window_roof_a.cgf",-4.4102,25.4213,12.0171,-0.854086671,-0.0280460605,1.59307211,1.25,1.25,1.25},
{"objects/intermediates/elements/window_roof_a.cgf",-4.4404,19.8773,11.8738,-0.854086671,-0.0280460605,1.59307211,1.2455,1.2455,1.2455},
{"objects/intermediates/elements/window_townhouse-a_100.cgf",1.7738,4.2085,1.5732,1.57079633,0,0.0249671636,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-g_60.cgf",-4.0453,4.0478,1.3116,1.57079633,0,0.0268397547,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-g_60.cgf",-3.7124,29.3411,2.0772,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_60.cgf",-6.3941,23.5488,2.0557,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",-3.5799,29.3411,7.1717,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",-6.3941,25.1844,7.1013,1.57079633,0,-1.57079633,0.91181,0.91181,1},
{"objects/intermediates/elements/window_stones_d.cgf",-0.3479,-0.6524,7.2497,1.57079491,-2.7319997e-09,-0.00386363365,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",-6.369,10.3671,7.2497,1.57079633,0,-1.57466033,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",-6.369,3.404,7.2497,1.57079633,0,-1.57466033,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",-3.9311,-0.6524,7.2497,1.57079491,-2.7319997e-09,-0.00386363365,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",3.0163,-0.6524,7.2497,1.57079491,-2.7319997e-09,-0.00386363365,1,1,1},
{"objects/intermediates/elements/window_castle_c.cgf",-6.3691,17.8925,7.3856,1.57350933,-6.39493591e-07,-1.56811333,0.91458,0.91458,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-6.3941,17.6261,3.1829,1.57079633,0,-1.57079633,1.01342,1.01342,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-6.3941,8.4238,3.2562,1.57079633,0,-1.57079633,1.01342,1.01342,1},
{"objects/manmade/common_fixtures/windows/window_shutter_rustic_removed.cgf",-6.2671,19.8983,10.132,0.174531737,-0.0349066045,1.55334349,1.7493,1.47,1.63317},
{"objects/manmade/common_fixtures/windows/window_shutter_rustic_removed.cgf",-6.2097,25.4243,10.3446,0.17249818,-0.0439477165,1.60495729,1.7493,1.47,1.63317},
{"objects/intermediates/elements/window_halftimber_a.cgf",-6.3271,12.2227,10.9766,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-1.4851,-0.6369,14.2189,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",3.6702,-0.6623,11.0027,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-6.3271,2.4195,10.9766,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",1.2279,-0.6369,14.2189,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.2999,-0.6623,11.011,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-4.1997,-0.6609,11.0251,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-6.3271,7.3839,10.9448,1.57079633,0,-1.57079633,1,1,1},
})
addBuilding("kupecka_09_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/kupecka/kupecka_09_house.cgf",0,0,1.1641,0,0,0,1,1,1},
{"objects/intermediates/elements/chimney_b.cgf",2.2361,11.0596,10.9468,-0.0698118606,-2.57259941e-08,-1.50412402,1.13,1.13,1.3221},
{"objects/intermediates/elements/window_townhouse-a_100.cgf",0.9623,4.5763,1.6369,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-c_100.cgf",4.4057,7.5297,1.1502,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-1.7376,20.7451,7.0786,1.57079633,0,-3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",2.5217,20.7451,7.0786,1.57079633,0,-3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",4.4088,3.4516,7.0786,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",4.4088,9.0057,7.0786,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-1.6564,-0.3867,7.0786,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",2.2811,-0.3867,7.0786,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",4.4057,15.6772,2.4317,1.57079633,0,1.57079633,1,1,1},
})
addBuilding("kupecka_10_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/kupecka/kupecka_10_house.cgf",0,0,0.2262,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",0.0654,-1.6258,9.0252,1.57271259,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",5.0641,25.3376,12.6244,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",2.8665,-0.3734,12.769,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-2.8305,-0.3734,12.769,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-2.7793,29.6164,8.7618,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",2.9092,29.6164,8.7618,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-2.8305,-0.3734,8.8431,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",2.9092,29.6164,12.769,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",1.6406,4.6112,1.7323,1.57079633,0,-0,0.79283,0.79283,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",2.8665,-0.3734,8.8431,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",-3.0433,4.64,1.6,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",-2.4417,29.6164,2.5613,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",1.2054,-0.8399,9.3414,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-1.1211,-0.84,9.3441,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",0.0541,-0.3856,13.9578,1.57079774,0,0,1,1,1},
})
addBuilding("kupecka_11_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/kupecka/kupecka_11_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-3.6658,-0.415,7.0881,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-0.0203,-0.415,7.0881,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",3.3633,-0.415,7.0881,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-k_60.cgf",-2.5015,4.6597,2.5528,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-k_60.cgf",-2.6765,29.6107,2.864,1.57079774,1.08200023e-09,3.14006247,1,1,1},
{"objects/intermediates/elements/window_townhouse-a_100.cgf",2.5527,4.6597,2.5024,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_25.cgf",3.0173,29.6158,10.4066,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",-0.1835,-0.415,13.5182,1.57079633,0,0,0.83285,0.83285,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-3.3504,-0.4139,10.4587,1.57152889,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",3.0418,-0.4139,10.4587,1.57152889,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-0.1429,-0.4139,10.4587,1.57152889,0,0,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",3.2746,29.6158,6.1108,1.570983,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a.cgf",-3.4259,29.6158,10.0584,1.5730421,8.50560509e-08,-3.14040896,1,1,1},
})
addBuilding("kupecka_13_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/kupecka/kupecka_13_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-g_60_noglass.cgf",-5.6078,24.1301,7.2315,1.57121832,1.44619431e-06,-1.57765034,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",-3.1054,29.9378,10.2518,1.54020852,2.89160039e-08,-3.14094345,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",4.0971,4.9067,1.6223,1.57079774,-7.74000384e-10,0.00109460162,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",0.6742,4.9028,1.6223,1.57079774,-7.74000384e-10,0.00109460162,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",0.6508,29.9378,1.9761,1.54020852,2.89160039e-08,-3.14094345,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",0.376,29.9378,10.2518,1.54020852,2.89160039e-08,-3.14094345,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-c_60.cgf",-5.6422,18.8601,1.4989,1.57080333,-9.7680002e-07,-1.57742334,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_60.cgf",-3.327,4.9152,1.6784,1.57082461,9.11999341e-09,-0.000644881162,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_60.cgf",-3.4132,29.9141,1.8236,1.57079491,-4.10000292e-10,3.14101283,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",3.5661,-0.0896,7.4729,1.5707935,-8.51999395e-10,-0.000602454773,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",-5.7278,6.3881,6.6042,1.57219833,6.53262322e-07,-1.57743434,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",-3.1089,-0.0857,7.4729,1.5707935,-8.51999395e-10,-0.000602454773,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",-5.6695,14.9296,6.8237,1.57180133,4.40633571e-07,-1.57764334,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",3.151,29.9329,7.1573,1.57079633,0,-3.12261645,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",0.2876,-0.0877,7.5119,1.5707935,-8.51999395e-10,-0.000602454773,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",3.5613,0.5081,11.5636,1.5733108,7.53872406e-07,3.14099303,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-2.883,0.5119,11.4591,1.5733108,7.53872406e-07,3.14099303,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",0.417,0.5102,11.4035,1.5733108,7.53872406e-07,3.14099303,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-5.6694,15.4994,11.4447,1.57180033,-4.6187969e-07,-1.57784434,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-5.7335,6.3265,11.4141,1.57200133,1.24704227e-06,-1.57784534,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-5.7027,9.7652,2.4194,1.57080633,3.31399673e-08,-1.57742434,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-5.1765,-0.6222,8.1328,1.57079763,-5.45430127e-07,0.791883601,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-6.3517,0.4816,8.0785,1.57079633,0,-2.34959298,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-5.6026,24.7493,2.4121,1.57080033,1.32560135e-08,-1.57742434,1,1,1},
})
addBuilding("leflirska_01_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/leflirska/leflirska_01_house.cgf",0,0,0.0843,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-25.7323,1.9737,7.4984,1.57079633,0,-1.53807086,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-25.6141,-1.6066,7.4984,1.57079633,0,-1.53807086,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-25.4923,-5.1054,7.4984,1.57079633,0,-1.53807086,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-13.0458,4.8656,7.3455,1.57079633,0,-3.10355085,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",-20.7276,1.3953,1.7498,1.57079633,0,-1.52982545,1,1,1},
{"objects/intermediates/elements/window_townhouse-g_60.cgf",-20.4436,-5.6317,2.7238,1.57079633,0,-1.52982545,1,1,1},
{"objects/intermediates/elements/window_townhouse-g_60.cgf",-20.5961,-1.9126,2.7238,1.57079633,0,-1.52982545,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",2.983,-0.0752,16.8836,1.56889956,7.48175363e-07,-3.10501339,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",2.9772,-6.1137,16.8741,1.56889956,7.48175363e-07,0.0365792591,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",6.0605,-2.9119,16.8793,1.568901,-3.37429867e-07,1.60737538,1,1,1},
{"objects/intermediates/elements/window_townhouse-h_100.cgf",-25.4198,-1.6119,15.0639,1.57079731,-1.01622727e-06,-1.53807188,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-c_60.cgf",-14.6447,4.8072,1.1502,1.57079633,0,-3.10347444,1,1,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-25.602,-1.6667,10.9795,1.57150341,-5.67646695e-07,-1.53807585,0.72802,0.72802,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-20.4115,4.5857,7.318,1.57150355,2.74446077e-07,-3.10637267,1.0185,1.01828,0.99979},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-25.7373,2.0699,10.9796,1.57150341,-5.67646695e-07,-1.53807585,0.72802,0.72802,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-25.4688,-5.3487,10.9795,1.57150341,-5.67646695e-07,-1.53807585,0.72802,0.72802,1},
{"objects/intermediates/elements/window_stones_d.cgf",6.5341,-3.1061,11.6408,1.57079731,-1.02020238e-06,1.61162017,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",2.7643,0.4616,11.6408,1.57079633,0,-3.10948581,1,1,1},
{"objects/intermediates/elements/window_townhouse-p_60.cgf",-0.6523,1.4177,7.5936,1.57016021,9.8256014e-08,1.60883662,1,1,1},
{"objects/intermediates/elements/window_townhouse-p_60.cgf",-6.1673,5.131,7.2762,1.57015839,-5.9506658e-07,-3.10355224,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",2.8103,0.4631,2.3536,1.57079633,0,-3.10948581,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",6.515,-2.9616,2.3617,1.57079633,0,1.60290371,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",6.515,-2.9616,7.6168,1.57079633,0,1.60290371,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",2.8103,0.4631,7.6168,1.57079633,0,-3.10948581,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-8.5315,5.0316,10.4411,1.57079633,0,-3.10300485,0.83446,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-14.4211,4.8208,10.4976,1.57079633,0,-3.10300485,0.78062,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-20.3766,4.5839,10.4976,1.57079633,0,-3.10300485,0.81847,1,1},
})
addBuilding("leflirska_03_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/leflirska/leflirska_03_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-29.8504,2.5174,6.9906,1.57085334,-1.52602032e-07,-1.53035857,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-29.5767,-4.248,6.9906,1.57085334,-1.52602032e-07,-1.53035857,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-29.7103,-0.9458,6.9906,1.57085334,-1.52602032e-07,-1.53035857,1,1,1},
{"objects/intermediates/elements/outhouse_castle_a_25.cgf",0.0748,4.0773,7.6825,1.57079633,0,1.56793033,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-i_60.cgf",-24.8991,2.883,0.176,1.57079633,0,-1.53055763,0.92195,0.92195,1.00001},
{"objects/intermediates/elements/doorway_townhouse-i_60.cgf",0.0686,1.8743,0.2108,1.57079733,-9.98566947e-07,1.56793132,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",-20.3552,-6.8222,6.2145,1.57079633,0,0.0268397547,1,1,1},
{"objects/intermediates/elements/window_castle_d.cgf",-0.251,1.6965,15.1319,1.57057733,6.86719273e-07,1.56793533,0.79432,1,1},
{"objects/intermediates/elements/window_castle_d.cgf",-0.2581,-0.0914,18.2482,-1.57101988,0.0206240625,-1.57366078,0.79432,1,1},
{"objects/intermediates/elements/window_castle_d.cgf",-0.2638,-1.9135,15.124,-1.57102126,0.00692869502,-1.57366212,0.79432,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-0.4204,-1.365,8.2067,1.57079433,-2.86399987e-09,1.56793233,0.84967,0.84967,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-0.4129,0.8451,8.2067,1.57079433,-2.86399987e-09,1.56793233,0.84967,0.84967,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-0.4282,-3.689,8.2067,1.57079433,-2.86399987e-09,1.56793233,0.84967,0.84967,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-23.4568,-6.9127,10.1697,1.57164491,1.04595268e-06,0.0208671088,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-29.5816,-4.1023,10.1661,1.5716435,-1.21770038e-07,-1.53037256,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-29.8458,2.4291,10.1661,1.5716435,-1.21770038e-07,-1.53037256,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-29.7068,-1.0067,10.1661,1.5716435,-1.21770038e-07,-1.53037256,1,1,1},
{"objects/intermediates/elements/window_townhouse-p_60.cgf",-24.7561,-0.669,2.6249,1.57079633,0,-1.53055763,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-0.5379,-3.0053,2.5729,1.57079633,0,-1.57366233,1,1,1},
{"objects/intermediates/elements/niche_a.cgf",-17.8431,-6.6904,10.1675,1.57079633,0,0.0364943953,0.76928,0.76928,0.76928},
{"objects/intermediates/elements/window_townhouse-j.cgf",-0.4181,-0.2566,9.628,1.57079633,0,1.56793033,1,1,1},
{"objects/intermediates/elements/window_townhouse-j.cgf",-0.4246,-2.5483,9.628,1.57079633,0,1.56793033,1,1,1},
})
addBuilding("leflirska_04_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/leflirska/leflirska_04_house.cgf",0,0,0.197,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-o_100.cgf",-10.8546,3.5598,5.6622,1.57079756,6.84667726e-07,-1.01074472,0.86595,0.86595,0.86595},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",2.0797,2.5796,5.3274,1.57079633,0,0.0400503768,0.88058,0.88058,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-3.4913,2.3261,5.3274,1.57079633,0,0.0400503768,0.88058,0.88058,1},
{"objects/intermediates/elements/outhouse_castle_a_25.cgf",9.0594,14.7863,7.4345,1.57079633,0,-3.10478708,1,1,1},
{"objects/intermediates/elements/window_townhouse-a_100.cgf",-11.2776,9.0749,1.3331,1.57079633,0,-1.5493559,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-9.9085,3.0504,9.4245,1.57079633,0,-0.676692158,0.80398,0.80398,0.90381},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-11.2445,8.1268,5.448,1.57079633,0,-1.5493559,0.88954,0.88954,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-11.2193,7.0811,9.4245,1.57079633,0,-1.5493559,0.88954,0.88954,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-11.3322,11.7645,5.448,1.57079633,0,-1.5493559,0.88954,0.88954,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-11.3331,11.8046,9.4245,1.57079633,0,-1.5493559,0.88954,0.88954,1},
{"objects/intermediates/elements/window_townhouse-g_60_noglass.cgf",13.6541,5.1559,7.8324,1.57073132,3.01468054e-07,1.61083801,0.78921,0.7031,1},
{"objects/intermediates/elements/window_townhouse-g_60_noglass.cgf",7.1051,2.7507,6.2033,1.57072984,-8.33139005e-08,0.040040451,1,1,1},
{"objects/intermediates/elements/window_townhouse-g_60_noglass.cgf",13.5528,7.2388,7.8324,1.5707303,-6.78344813e-07,1.61083703,0.78921,0.7031,1},
{"objects/intermediates/elements/window_townhouse-g_60_noglass.cgf",11.0559,2.909,6.2033,1.57072984,-8.33139005e-08,0.040040451,1,1,1},
{"objects/intermediates/elements/window_townhouse-g_60_noglass.cgf",13.481,9.2303,7.8324,1.57073132,3.01468054e-07,1.61083801,0.78921,0.7031,1},
{"objects/intermediates/elements/window_townhouse-g_60_noglass.cgf",13.5462,7.2388,7.8324,1.57073132,3.01468054e-07,1.61083801,0.78921,0.7031,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",8.1732,2.7947,1.6002,1.57044694,-7.48521032e-08,0.0400518191,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_60.cgf",-11.3501,12.3318,1.5629,1.57079633,0,-1.5493639,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-4.1693,2.2989,8.4573,1.57079633,0,0.0400503768,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",0.7426,2.4958,8.4573,1.57079633,0,0.0400503768,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-9.0429,1.9325,5.7834,1.5682319,-7.50342426e-07,0.566164783,0.83113,0.83113,0.83113},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-11.5399,5.8385,5.7877,1.5682319,-7.50342426e-07,-2.57542787,0.83113,0.83113,0.83113},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",2.3625,2.5606,2.0919,1.57079633,0,0.0400418932,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",13.5706,12.2889,8.1211,1.57079633,0,1.61083703,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",13.8044,5.8767,2.0919,1.57079633,0,1.61083703,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-2.8885,2.3502,2.0919,1.57079633,0,0.0400418932,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",13.6245,10.366,2.0919,1.57079633,0,1.61083703,1,1,1},
})
addBuilding("leflirska_05_house","Complete Houses TEST",{
{"objects/intermediates/elements/chimney_a.cgf",0,0,10.5701,0,0,0,1.28,1.28,1.28},
{"objects/manmade/structures/living/houses/unique/kutna_hora/leflirska/leflirska_05_house.cgf",-6.69,3.6829,0.0715,0,0,0,1,1,1},
{"objects/intermediates/elements/window_roof_a.cgf",0.2858,8.2385,11.7466,-0.820304444,-3.10320312e-07,-0.0349066722,1.3794,1.3794,1.3794},
{"objects/manmade/structures/living/houses/door_attic_house_1s_4r_b_static.cgf",-0.2198,10.0484,9.3342,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-f_60.cgf",13.6199,9.733,1.125,1.5710721,1.68344028e-07,-3.13255721,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",3.8402,9.6847,2.0743,1.57079633,0,3.14159265,0.63404,0.63404,1},
{"objects/intermediates/elements/window_stones_d.cgf",-6.2059,0.4503,6.4585,1.57079633,0,-1.57079633,0.63404,0.63404,1},
{"objects/intermediates/elements/window_stones_d.cgf",18.8447,0.4768,6.5967,1.57079633,0,1.57079633,0.63404,0.63404,1},
{"objects/intermediates/elements/window_stones_d.cgf",-2.9442,9.7903,6.4585,1.57079633,0,3.14159265,0.63404,0.63404,1},
{"objects/intermediates/elements/window_stones_d.cgf",18.8447,5.4551,6.5967,1.57079633,0,1.57079633,0.63404,0.63404,1},
{"objects/intermediates/elements/window_stones_d.cgf",-6.2059,6.8415,6.4585,1.57079633,0,-1.57079633,0.63404,0.63404,1},
{"objects/intermediates/elements/window_stones_d.cgf",-6.2059,3.6593,6.4585,1.57079633,0,-1.57079633,0.63404,0.63404,1},
{"objects/intermediates/elements/window_stones_d.cgf",3.8402,9.6554,6.5336,1.57079633,0,3.14159265,0.63404,0.63404,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",11.664,9.1178,5.8649,1.57079633,0,0.00881623479,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",12.786,9.1277,7.3153,1.57079633,0,0.00881623479,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",13.792,9.1366,5.8649,1.57079633,0,0.00881623479,1,1,1},
{"objects/intermediates/elements/window_castle_c_60.cgf",-1.2172,6.1713,1.8532,1.57079633,0,-1.57079633,0.73751,0.73751,0.73751},
})
addBuilding("leflirska_06_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/leflirska/leflirska_06_house.cgf",0,0,0.5667,0,0,0,1,1,1},
{"objects/characters/assets/doors/lvl4_doors_townhouse_j_doorway.cgf",5.4352,1.1403,0.4767,0,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-j_60.cgf",5.1421,1.6541,0.5348,1.57079633,0,-1.57275833,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",25.1367,1.5339,1.6029,1.57079633,0,1.54295342,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",25.1367,1.5339,1.6,1.57079633,0,1.54295342,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",25.232,-4.1636,6.9052,1.57079733,9.92797501e-07,1.58514945,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",25.1474,1.7326,6.9052,1.57079633,0,1.58515044,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",5.1319,-2.854,2.5769,1.57079633,0,-1.57275833,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",25.232,-4.1632,6.9052,1.57079633,0,1.58515044,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-f_60.cgf",16.3101,-6.6063,2.1018,1.57079633,0,-0.0727462229,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-f_60.cgf",16.3099,-6.6063,2.1038,1.57079633,0,-0.0727462229,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",0.1569,2.4402,7.2193,1.56656632,7.47915581e-07,-1.57138833,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",25.1284,-2.0945,12.1142,1.56656532,-0.00158500288,1.57079668,0.83611,0.83611,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",0.1927,0.7287,12.1142,1.56656532,-0.00158500288,-1.57079597,0.83611,0.83611,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",25.1209,-0.2402,12.1142,1.56656532,-0.00158500288,1.57079668,0.83611,0.83611,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",0.1894,-1.0509,12.1142,1.56656532,-0.00158500288,-1.57079597,0.83611,0.83611,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",0.147,-3.0863,7.219,1.56656622,3.89159967e-07,-1.55642817,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",0.1469,-3.0863,7.219,1.56656721,-6.20125333e-07,-1.55642918,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",10.2551,-6.1651,6.9916,1.57079633,0,-0.0727462229,0.71855,0.71855,1},
{"objects/intermediates/elements/window_stones_d.cgf",4.9734,-5.7689,7.018,1.57079633,0,-0.0727462229,0.71855,0.71855,1},
{"objects/intermediates/elements/window_stones_d.cgf",10.2551,-6.1538,2.7538,1.57079633,0,-0.0727462229,0.71855,0.71855,1},
{"objects/intermediates/elements/window_stones_d.cgf",21.183,-6.9708,2.7538,1.57079633,0,-0.0727462229,0.71855,0.71855,1},
{"objects/intermediates/elements/window_stones_d.cgf",21.183,-6.9708,7.2349,1.57079633,0,-0.0727462229,0.71855,0.71855,1},
{"objects/intermediates/elements/window_stones_d.cgf",10.2551,-6.1538,2.7647,1.57079633,0,-0.0727462229,0.71855,0.71855,1},
{"objects/intermediates/elements/window_stones_d.cgf",21.1831,-6.9708,2.7496,1.57079633,0,-0.0727462229,0.71855,0.71855,1},
})
addBuilding("pach_06_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/pach/pach_06_house.cgf",0,0,2.8685,0,0,0,1,1,1},
{"objects/intermediates/elements/window_cellar_b_200.cgf",9.6883,-6.5384,1.654,1.52765106,3.00898052e-07,1.61146959,1,1,1},
{"objects/intermediates/elements/doorway_blocks_a.cgf",7.3835,-8.552,1.2475,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",2.4179,-0.513,4.05,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",6.3847,-8.5538,4.378,1.57079633,0,0,1.0601,0.85935,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",9.6159,-2.6895,4.378,1.57079633,0,1.57079633,1.0601,0.85935,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",2.5471,-8.5502,4.378,1.57079633,0,0,1.0601,0.85935,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",9.6159,-6.3715,4.378,1.57079633,0,1.57079633,1.0601,0.85935,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",6.2018,-0.5165,4.378,1.57079633,0,-3.14159265,1.0601,0.85935,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-8.4956,-4.9207,7.7138,1.56703232,-6.19919784e-07,-1.56900032,1,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-8.4956,-4.1795,7.7138,1.56703232,-6.19919784e-07,-1.56900032,1,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",9.6143,-4.1468,7.7108,1.59159272,-6.75798725e-07,1.57259242,1,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",9.6143,-4.888,7.7108,1.59159272,-6.75798725e-07,1.57259242,1,1,1},
})
addBuilding("pach_13_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/pach/pach_13_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-10.4166,-1.8918,4.0246,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",-20.2486,3.7346,5.4544,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",-14.462,6.0507,5.4544,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",-10.529,6.0507,5.4544,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",-16.8533,-1.9017,5.4544,1.57079633,0,0,1,1,1},
})
addBuilding("pach_14_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/pach/pach_14_house.cgf",0,0,0.0155,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",1.2728,4.0213,1.125,1.57079633,0,-3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60-beige.cgf",-5.968,-1.1891,2.334,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60-beige.cgf",-1.9576,-3.9787,2.3569,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60-beige.cgf",6.032,-0.0014,2.4196,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60-beige.cgf",-1.9633,4.0213,2.3461,1.57079633,0,-3.14159265,1,1,1},
})
addBuilding("platnerska_01_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/platnerska/platnerska_01_house.cgf",0,0,0.9307,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-11.6938,-6.1467,7.049,1.55651899,-4.3848829e-07,-1.29641437,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-12.5895,-2.9646,7.049,1.55651899,-4.3848829e-07,-1.29641437,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-6.1326,5.0688,6.7612,1.55652031,-8.73799999e-09,-2.83087244,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-13.4788,0.1946,7.049,1.55651899,-4.3848829e-07,-1.29641437,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_100.cgf",1.7344,5.4878,1.4657,1.56138962,-1.83371929e-07,1.84246392,1,1,1},
{"objects/intermediates/elements/window_townhouse-h_100.cgf",1.8096,5.1008,7.2095,1.56778456,2.71728144e-07,1.84274999,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",17.2481,2.0201,1.4728,1.56942136,-5.29079961e-08,1.8347651,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_100.cgf",-8.2444,0.5338,1.4985,1.57171755,7.81936296e-07,-1.28931389,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",10.9223,6.7292,2.2427,1.58322652,-1.06855219e-06,-2.87577634,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",16.2421,5.5163,2.1723,1.583227,-2.68164042e-07,1.83661236,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",-7.264,-2.9497,1.572,1.5637574,7.49526738e-07,-1.30728281,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",-6.7511,-4.8509,1.572,1.5637574,7.49526738e-07,-1.30728281,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",-2.2425,6.2967,3.1621,1.56375915,1.02543486e-06,-2.84358095,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-12.0809,-4.6493,10.9313,1.54491522,-4.47675498e-07,-1.28524448,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-13.0143,-1.274,10.9299,1.55667858,-0.00327325416,-1.29939095,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-g.cgf",16.3552,5.1595,5.6566,1.57077794,-1.42664368e-06,1.85323817,1,1,1},
{"objects/intermediates/elements/window_townhouse-j.cgf",-12.8426,-1.8117,13.6155,1.57558984,0.00248765239,-1.32343335,1,1,1},
{"objects/intermediates/elements/window_townhouse-j.cgf",-12.2008,-4.119,13.6147,1.58543972,3.83524506e-07,-1.27654688,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",13.952,-1.275,6.4815,1.57079633,0,0.275673684,1.18272,1.74041,1.32895},
{"objects/intermediates/elements/window_timber-g.cgf",16.239,5.6029,6.8891,1.57079633,0,-1.29081268,1.60005,1.32895,1.32895},
{"objects/intermediates/elements/window_timber-g.cgf",17.4395,1.4279,6.1213,1.57079633,0,-1.29081268,1.32895,1.32895,1.32895},
{"objects/intermediates/elements/window_timber-g.cgf",7.8405,5.8778,6.2655,1.57079633,0,0.279983305,2.51378,1.32895,1.32895},
{"objects/intermediates/elements/window_timber-g.cgf",17.4824,1.2784,6.5924,1.57079633,0,-1.29081268,1.18272,1.74041,1.32895},
{"objects/intermediates/elements/window_timber-g.cgf",17.2801,1.982,5.653,1.57079633,0,-1.29081268,1.32895,1.32895,1.32895},
{"objects/intermediates/elements/window_timber-g.cgf",11.2765,-2.0318,6.2655,1.57079633,0,0.275673684,2.51378,1.32895,1.32895},
{"objects/intermediates/elements/window_timber-g.cgf",10.5127,6.6462,6.4815,1.57079633,0,0.279983305,1.18272,1.74041,1.32895},
{"objects/intermediates/elements/window_timber-g.cgf",12.7555,-1.6135,5.9964,1.57079633,0,0.275673684,1.32895,1.32895,1.32895},
{"objects/intermediates/elements/window_timber-g.cgf",7.2639,5.712,5.7682,1.57079633,0,0.279983305,1.32895,1.32895,1.32895},
{"objects/intermediates/elements/window_timber-g.cgf",8.027,-2.951,6.4998,1.57079633,0,0.275673684,2.21317,1.32895,1.32895},
{"objects/intermediates/elements/window_timber-g.cgf",9.3178,6.3026,5.9964,1.57079633,0,0.279983305,1.32895,1.32895,1.32895},
{"objects/intermediates/elements/window_timber-g.cgf",5.1427,5.1021,5.9844,1.57079633,0,0.279983305,1.60005,1.32895,1.32895},
{"objects/intermediates/elements/window_timber-g.cgf",17.2371,2.1315,6.3764,1.57079633,0,-1.29081268,2.51378,1.32895,1.32895},
{"objects/intermediates/elements/window_timber-g.cgf",13.011,-1.5412,5.5298,1.57079633,0,0.275673684,1.32895,1.32895,1.32895},
{"objects/intermediates/elements/window_timber-g.cgf",10.6992,-2.1952,5.7682,1.57079633,0,0.275673684,1.32895,1.32895,1.32895},
{"objects/intermediates/elements/window_timber-g.cgf",8.5753,-2.7959,5.9844,1.57079633,0,0.275673684,1.60005,1.32895,1.32895},
{"objects/intermediates/elements/window_timber-g.cgf",9.5729,6.3759,5.5298,1.57079633,0,0.279983305,1.32895,1.32895,1.32895},
{"objects/intermediates/elements/window_timber-g.cgf",4.595,4.9446,6.4998,1.57079633,0,0.279983305,2.21317,1.32895,1.32895},
{"objects/intermediates/elements/window_timber-g.cgf",15.0069,-0.9766,5.7936,1.57079633,0,0.275673684,2.46019,1.32895,1.32895},
{"objects/intermediates/elements/window_timber-g.cgf",11.5663,6.9491,5.7936,1.57079633,0,0.279983305,2.46019,1.32895,1.32895},
{"objects/manmade/structures/living/houses/unique/kutna_hora/platnerska/platnerska_01_house_wallpainting.cgf",-0.07666,-0.00497,0.9307,0,0,0,0.993902,0.998274,1},
})
addBuilding("platnerska_03_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/platnerska/platnerska_03_house.cgf",0,0,0.0383,0,0,0,1,1,1},
{"objects/characters/assets/doors/lvl4_doors_townhouse_j_doorway.cgf",-2.9756,-5.5659,0.1742,0,0,3.14159265,1,1,1},
{"objects/intermediates/elements/oriel_a.cgf",-0.0726,-10.8987,5.1627,1.56461902,-3.92608154e-07,-0.00379011222,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-j_100.cgf",-3.3994,14.0232,0.1193,1.57068319,2.47520061e-07,-3.13721707,0.91984,0.91984,1},
{"objects/intermediates/elements/doorway_townhouse-i_100.cgf",-3.5106,-5.8898,0.1825,1.60041048,5.57896024e-07,-0.0247761209,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",3.1489,-5.9368,1.7143,1.62908406,-1.63327916e-07,0.0126725691,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-3.3871,-10.8704,6.4103,1.57147376,3.54153577e-07,0.0156554957,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-3.4122,13.9552,6.4103,1.57147374,-8.05403898e-07,3.13979519,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",3.0308,-10.8704,6.4103,1.57147376,3.54153577e-07,0.0156554957,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",3.0477,13.9685,6.4103,1.61302902,-3.20439761e-07,-3.12677534,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",0.3128,14.041,2.285,1.57079633,0,3.13372677,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",2.6827,14.041,2.285,1.57079633,0,3.13372677,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",-0.0895,-10.9114,11.9999,1.56784486,5.95020403e-08,-0.00379292855,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/platnerska/platnerska_03_house_wallpainting.cgf",-0.00011,-0.19101,0.0383,0,0,0,0.998322,0.983257,1},
})
addBuilding("platnerska_07_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/platnerska/platnerska_07_house.cgf",0,0,0.2927,0,0,0,1,1,1},
{"objects/characters/assets/doors/lvl4_doors_townhouse_j_doorway.cgf",-1.5855,-8.1453,0.2927,0,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-k_100.cgf",-2.2109,16.985,1.8897,1.52436562,1.71864008e-07,3.12234821,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-j_100.cgf",-2.1228,-8.4668,0.3462,1.57161657,1.97610199e-07,-0.00393010425,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",-2.0326,-13.2688,7.0861,1.55288225,-1.20401494e-06,0.0016023785,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",-2.7127,16.8023,6.9491,1.55762573,0.000368235879,-3.12261563,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",0.6936,16.8114,6.9491,1.55288204,4.57739968e-08,-3.13211418,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",2.0902,-13.2688,7.0861,1.55288225,-1.20401494e-06,0.0016023785,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",-5.1093,12.5816,6.9491,1.56841132,0.00036755428,-1.57620277,1,1,1},
{"objects/intermediates/elements/window_townhouse-h_100.cgf",2.1586,-8.4702,2.3363,1.57211862,1.85655894e-07,0.00613628199,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",1.7819,16.9404,2.1488,1.53795257,-8.23127825e-07,-3.14121217,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",-0.0877,-13.2489,11.911,1.56269852,-1.14519995e-08,-2.82840388e-06,1,1,1},
})
addBuilding("platnerska_08_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/platnerska/platnerska_08_house.cgf",0,0,0.4992,0,0,0,1,1,1},
{"objects/intermediates/elements/chimney_b.cgf",-7.0753,-0.9011,10.8147,-0.122173129,-3.03246097e-07,0.593411282,1.26,1.26,1.26},
{"objects/intermediates/elements/oriel_kh_a.cgf",-9.0009,-12.6998,4.678,1.57079633,0,0.637648865,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-k_60.cgf",-0.7038,1.3096,2.233,1.57079633,0,2.10376772,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-k_60.cgf",-22.2405,-11.6443,1.7962,1.57171969,-1.10729977e-07,-0.999675947,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",-2.0148,-7.5187,7.0074,1.57079767,-4.43773656e-07,0.63837559,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",-17.4267,-18.9412,7.0074,1.57079677,1.34404091e-06,0.632681614,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",-13.0868,-15.7236,7.0074,1.57079767,-4.43773656e-07,0.63837559,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",-24.8394,-16.9714,7.0074,1.57079633,0,-1.01306351,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",-26.598,-14.1523,7.0074,1.57079633,0,-1.01306351,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",-23.0585,-19.8265,7.0074,1.57079633,0,-1.01306351,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_60.cgf",-8.9199,-12.6997,1.5508,1.57079633,0,0.638152428,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",1.2316,-1.9922,6.6195,1.57079633,0,2.10220936,0.7809,0.7809,0.7809},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",0.6211,-0.9536,7.9924,1.57079633,0,2.10220936,0.7809,0.7809,0.7809},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-24.8506,-16.9211,12.5645,1.56495657,-5.35601954e-07,-1.01306323,1,1.24401,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-0.0036,0.1092,6.6195,1.57079633,0,2.10220936,0.7809,0.7809,0.7809},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",1.0271,-1.6441,2.5593,1.57079633,0,2.10220936,0.76928,0.76928,0.76928},
})
addBuilding("radnicni_01_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_01_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-c.cgf",12.7589,-3.2719,7.4372,1.58330541,3.35185899e-07,1.56994331,1,1,1},
{"objects/intermediates/elements/window_townhouse-c.cgf",7.0069,5.7145,7.4379,1.58330513,1.09098119e-06,3.14073987,1,1,1},
{"objects/intermediates/elements/window_townhouse-c.cgf",12.764,2.6135,7.4372,1.58330541,3.35185899e-07,1.56994331,1,1,1},
{"objects/intermediates/elements/window_townhouse-c.cgf",12.7615,-0.3131,7.4372,1.58330541,3.35185899e-07,1.56994331,1,1,1},
{"objects/intermediates/elements/window_townhouse-c.cgf",2.2857,5.7594,7.4498,1.58330513,1.09098119e-06,3.14073987,1,1,1},
{"objects/intermediates/elements/window_roof_a.cgf",0.347,3.8058,17.033,-0.991683079,-0.0285334748,-0.0331107733,1,1,1},
{"objects/intermediates/elements/window_roof_a.cgf",-6.4025,3.8641,17.033,-0.991683079,-0.0285334748,-0.0331107733,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/wallpainting_radnicni_01.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_100.cgf",6.7528,-2.7879,1.6617,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",12.7673,2.5861,10.8488,1.57036333,9.63882369e-07,1.57986736,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",2.1675,5.7769,10.8357,1.57036499,5.42375985e-07,-3.13252044,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",6.7543,2.2549,1.6341,1.57036333,9.63882369e-07,1.57986736,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",12.7947,-0.431,10.8488,1.57036333,9.63882369e-07,1.57986736,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",12.8208,-3.3137,10.8538,1.57036333,9.63882369e-07,1.57986736,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",6.8975,5.7452,10.8357,1.57036499,5.42375985e-07,-3.13252044,1,1,1},
{"objects/intermediates/elements/window_townhouse-h_60.cgf",-2.3089,5.7707,7.1083,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-h_60.cgf",-6.2477,5.7975,7.1083,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-10.846,-4.982,6.7776,1.57049929,-4.97779965e-07,-0.0414422503,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-10.7819,-4.982,10.2625,1.57049929,-4.97779965e-07,-0.0414422503,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-12.6814,0.4525,17.101,1.59740371,-0.00357485519,-1.51912343,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",12.8078,-0.1686,17.101,1.5756634,4.72365849e-07,1.5808754,1,1,1},
{"objects/intermediates/elements/window_townhouse-j.cgf",-4.2537,5.7843,10.1435,1.57489623,0.0617717327,3.13672334,1,1,1},
})
addBuilding("radnicni_02_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_02_house.cgf",0,0,0.0323,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",7.1696,-2.6787,6.2974,1.57091933,-1.10694827e-06,1.57253533,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-4.9144,-1.4197,6.7994,1.57091933,2.12472001e-07,-1.55799124,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",7.1696,2.3775,6.2974,1.57320433,-9.49619805e-08,1.57253633,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-f_100.cgf",7.2002,-0.2029,1.1425,1.5531661,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-h_60.cgf",7.1956,3.0522,1.479,1.55591485,3.37269752e-07,1.5844158,1,1,1},
{"objects/intermediates/elements/window_townhouse-h_60.cgf",7.1766,-3.7432,1.479,1.56287812,-8.46639969e-08,1.58441454,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-9.8473,0.8663,2.9561,1.56782633,1.15844347e-06,0.0207794301,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-4.9064,-1.8203,4.0415,1.57501542,8.31072065e-07,-1.55839122,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",7.1582,1.3511,11.0651,1.57079633,0,1.57114433,1,1.52603,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",7.1582,-1.6284,11.0651,1.57079633,0,1.57114433,1,1.52603,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-14.8972,3.3718,6.1078,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-14.8962,0.6382,6.147,1.57079533,1.00109779e-06,-1.56859933,0.94616,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/wallpainting_radnicni_02.cgf",0,0,0.0323,0,0,0,1,1,1},
})
addBuilding("radnicni_04_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_04_house.cgf",0,0,0.1429,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-c.cgf",-6.2975,3.0398,2.5814,1.56396997,0.000741865697,-1.5635138,1,1,1},
{"objects/intermediates/elements/window_townhouse-c.cgf",-6.2013,4.0006,6.8647,1.56396997,0.000741865697,-1.5635138,1,1,1},
{"objects/intermediates/elements/window_townhouse-c.cgf",-6.194,12.2331,6.8691,1.56396997,0.000741865697,-1.5635138,1,1,1},
{"objects/intermediates/elements/window_townhouse-c.cgf",-6.2183,-0.138,6.865,1.56396997,0.000741865697,-1.5635138,1,1,1},
{"objects/intermediates/elements/window_townhouse-c.cgf",-3.5689,-5.0002,6.865,1.56397106,0.000742389423,-0.486097685,1,1,1},
{"objects/intermediates/elements/window_townhouse-c.cgf",-6.194,8.5102,6.8503,1.56396997,0.000741865697,-1.5635138,1,1,1},
{"objects/intermediates/elements/window_townhouse-c.cgf",0.4884,-7.1507,6.865,1.56397106,0.000742389423,-0.486097685,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",3.0244,5.3953,6.3645,1.57540919,4.27819892e-07,1.51380547,1,1,1},
{"objects/intermediates/elements/window_castle_f_100.cgf",3.0668,5.2016,2.2976,1.56848521,-9.78239253e-08,1.50839418,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",11.0672,-1.0424,5.8214,1.5707658,5.64876096e-07,2.71111466,1,1,1},
{"objects/intermediates/elements/window_townhouse-g_100.cgf",6.2962,-10.2798,5.6642,1.56886154,3.45130843e-05,-0.486191248,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",-6.2576,8.5867,1.907,1.55368712,-4.37767725e-07,-1.57213337,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",3.3173,8.2283,5.8729,1.58392698,1.03542028e-06,1.51793103,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_100.cgf",3.2775,8.4826,1.6064,1.5643752,-3.33582024e-07,1.50838788,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/wallpainting_radnicni_04.cgf",0,0,0.1429,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",6.5488,1.0325,6.2483,1.57076718,8.6692895e-07,2.71111497,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",0.7933,-7.4285,2.0266,1.53773171,0.0217968497,-0.498304283,1,1,1},
})
addBuilding("radnicni_05_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_05_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",-6.1997,7.272,1.7148,1.56889674,2.43100181e-07,-1.46625965,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_60.cgf",-2.1528,-7.545,1.4945,1.57079633,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/rradnicni_05_house_wallpainting.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",-5.4506,-0.7408,6.3809,1.56621253,0.00890371627,-1.49679094,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",-6.0971,7.0011,6.3809,1.56621253,0.00890371627,-1.49679094,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",-5.1447,-4.5634,6.3809,1.56621253,0.00890371627,-1.49679094,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-5.3561,-3.0503,2.1242,1.57079633,0,-1.49892883,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",3.2638,-7.5007,2.1242,1.57079633,0,-0.0153981056,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-5.7371,1.5509,2.1242,1.57079633,0,-1.49892883,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",1.118,-7.5013,2.1242,1.57079633,0,-0.0153981056,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",1.4158,-7.3994,6.5912,1.56628791,-0.000493025155,0.00525776292,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-1.4308,-7.3994,6.5798,1.56628791,-0.000493025155,0.00525776292,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",0.0547,-7.3994,8.5373,1.56628791,-0.000493025155,0.00525776292,1,1,1},
})
addBuilding("radnicni_08_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_08_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/outhouse_castle_a_60.cgf",-11.5144,-2.8128,6.0782,1.56177825,-5.51407804e-07,-1.5771284,1.31975,1.31975,1.18382},
{"objects/intermediates/elements/window_townhouse-g_100_noglass.cgf",-11.3126,2.3803,6.9628,1.56674579,9.51624639e-07,-1.53773674,0.48048,0.48048,1},
{"objects/intermediates/elements/window_townhouse-g_100_noglass.cgf",-11.3005,3.2267,6.2056,1.56674579,9.51624639e-07,-1.53773674,0.63553,0.63553,1},
{"objects/intermediates/elements/window_townhouse-g_100_noglass.cgf",-11.3227,0.719,6.9628,1.56674579,9.51624639e-07,-1.53773674,0.48048,0.48048,1},
{"objects/intermediates/elements/window_townhouse-g_100_noglass.cgf",-11.3311,-0.1141,6.2055,1.56674579,9.51624639e-07,-1.53773674,0.63553,0.63553,1},
{"objects/intermediates/elements/window_townhouse-g_100_noglass.cgf",-11.3108,1.536,6.2056,1.56674579,9.51624639e-07,-1.53773674,0.63553,0.63553,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",11.1851,-3.1998,6.2665,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",11.1851,0.0238,6.2665,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",11.1851,3.2006,6.2665,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",-11.5256,-0.7839,1.1484,1.56829432,-8.93659993e-08,-1.56767032,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_60.cgf",10.5838,-1.0759,1.6267,1.57162033,1.56559968e-07,1.57041633,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",10.5882,2.3525,1.4799,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",11.1706,1.1213,11.0438,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",11.1922,-1.1351,11.0438,1.57079633,0,1.57079633,1,1,1},
})
addBuilding("radnicni_09_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_09_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-8.9596,1.7991,7.3074,1.57079633,0,-1.51025909,1,1,1},
{"objects/intermediates/elements/window_castle_f_100.cgf",-8.91,0.9811,2.9059,1.57079633,0,-1.51025909,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-8.7711,-1.3101,7.0203,1.5707953,-9.69278882e-07,-1.51026006,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_100.cgf",-8.7449,-1.7418,2.6119,1.57079633,0,-1.51025909,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",4.0384,4.5842,2.1856,1.56885628,1.17899382e-06,1.58644449,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",4.0892,0.9277,2.1856,1.56885628,1.17899382e-06,1.58644449,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",8.506,3.9533,7.2156,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",8.4985,0.7105,7.2156,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",8.4975,-2.5671,7.2156,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",5.4634,-5.5215,7.2156,1.57079633,0,0.176371656,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_60.cgf",4.1503,-2.9511,2.2361,1.57079633,0,1.5867925,1,1,1},
})
addBuilding("radnicni_10_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_10_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",4.9539,-3.1399,1.6045,1.56796232,5.78540192e-07,1.56697032,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",4.9436,1.7915,1.9083,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",10.1402,0.7151,10.3313,0,1.57079631,0,0.91771,1.33364,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",9.8938,-0.0198,6.6293,-0,1.57079631,0,0.91771,1.06023,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",9.8969,3.175,6.6293,0,-1.57079631,0,0.91771,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",10.1402,-0.6374,10.3313,-0,-1.57079631,0,0.91771,1.33364,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",9.8928,-3.1915,6.6293,0,-1.57079631,0,0.91771,1.06422,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",9.9071,3.1864,6.6505,-0,1.57079631,-0,1,1,1},
})
addBuilding("radnicni_11_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_11_house.cgf",0,0,0.3151,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",3.7783,6.9883,1.6,1.5707932,-4.95478229e-07,1.899633,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-c_60.cgf",-1.0215,-3.9368,1.5,1.56900788,-5.14019904e-08,0.101201909,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",4.0615,-3.4225,2.2938,1.56958706,1.01510973e-06,0.102296486,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",8.1499,-5.2085,7.0024,1.57079633,0,1.89984688,1.1331,1.12624,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",4.4605,5.5962,6.9663,1.57079633,0,1.89984688,1.16934,1.11028,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",6.3084,0.1845,6.9663,1.57079633,0,1.89984688,1.08296,1.11028,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",2.9577,-8.6569,7.015,1.57079633,0,0.0928510012,1.28565,1,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-0.3575,-8.9656,7.015,1.57079633,0,0.0928510012,1.02205,1,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",6.3249,-8.3434,7.015,1.57079633,0,0.0928510012,1.18506,1,1},
})
addBuilding("radnicni_12_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_12_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",1.3667,-2.5869,2.3413,1.57079733,-1.00021296e-06,1.57122133,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_100.cgf",-15.7031,-0.274,3.3069,1.55516077,-4.7784196e-07,-1.55665877,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",-15.6198,4.2266,6.8675,1.5569387,-7.52584236e-07,-1.58807995,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",6.3659,-3.6694,6.898,1.57079833,-1.99995576e-12,1.57079833,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",6.3659,3.6274,6.898,1.57079833,-1.99995576e-12,1.57079833,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",6.3659,0.0126,6.898,1.57079833,-1.99995576e-12,1.57079833,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-15.6814,3.8541,3.6787,1.55919295,-1.4070993e-07,-1.5854717,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",1.3649,1.8027,2.0722,1.57079633,0,1.57119233,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",1.3649,2.7122,2.0722,1.57079633,0,1.57119233,1,1,1},
})
addBuilding("radnicni_16_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_16_house.cgf",0,0,2.102,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_16_int_d.cgf",31.0998,-33.1547,4.5385,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_16_int_c.cgf",31.0998,-33.1547,0.095,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-o_100.cgf",33.8571,-36.6245,9.8651,1.57079576,-0.000190708352,0.485110086,0.92493,0.86248,0.95327},
{"objects/intermediates/elements/window_townhouse-o_100.cgf",29.6051,-38.8734,9.8651,1.5707977,-3.36864196e-07,0.481021875,0.92493,0.86248,0.95327},
{"objects/intermediates/elements/stove_tiled_b.cgf",25.6071,-34.8792,8.079,0,0,-1.02974472,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-k_100.cgf",34.1301,-36.4755,5.8001,1.56885221,-6.05216291e-07,0.493216147,1,1,0.95293},
{"objects/intermediates/elements/doorway_blocks_a.cgf",16.3308,-22.0937,2.3012,1.57079633,0,-1.06198739,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100_half-red.cgf",34.1296,-29.6396,1.2119,1.55879877,3.18187854e-07,2.09873332,1,1,1.0623},
{"objects/intermediates/elements/doorway_townhouse-e_100_half-red.cgf",31.1595,-29.0379,1.2223,1.55879847,7.57937654e-07,-2.61365573,1,1,1.06467},
{"objects/intermediates/elements/doorway_townhouse-e_100_half-red.cgf",29.5706,-14.2732,2.2119,1.57799059,-3.59814077e-07,0.521811313,1,1,1.03377},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",26.627,-31.5723,9.2437,1.55831861,-1.05145411e-06,-2.61782588,0.97183,1,1},
{"objects/intermediates/elements/doorway_blocks_c.cgf",29.74,-33.355,1.2189,1.57079633,0,-2.61653736,1,1,1.03281},
{"objects/intermediates/elements/doorway_blocks_c.cgf",27.5477,-33.4651,1.2189,1.57079755,7.06215769e-07,2.09584963,1,1,1.00205},
{"objects/intermediates/elements/doorway_blocks_c.cgf",32.8208,-31.5746,1.2189,1.57079633,0,-2.61653736,1,1,1.01832},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",31.1268,-29.0644,9.2078,1.57079669,1.36602509e-06,-2.61799465,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",28.5836,-30.4317,5.1545,1.55982329,9.28904719e-07,-2.62214463,1,1,1.14477},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",31.6833,-28.742,5.1976,1.58136062,9.18697866e-07,-2.60134903,1,1,1.03292},
{"objects/intermediates/elements/doorway_townhouse-b_100.cgf",34.2604,-31.9113,9.565,1.57079562,1.22474512e-06,-1.04719844,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_100.cgf",35.6095,-26.4915,8.5429,1.57079633,0,-2.61799328,1,1,1.03331},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",39.6913,-33.3101,14.4729,1.57002008,-1.67380025e-07,0.511619739,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",25.5881,-32.1256,5.4042,1.57241203,8.410927e-07,-2.62210561,1,1,1.16126},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",29.6947,-38.8806,5.3354,1.56810927,-5.93600407e-08,0.495529673,1,1,1.03651},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",24.8693,-32.5183,2.3629,1.57241203,8.410927e-07,-2.62210561,1,1,0.77076},
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/wallpaintings_townhall_radnicni16_c.cgf",37.75146,-29.91627,6.9343,0,0,0,0.997655,0.995653,1},
})
addBuilding("radnicni_16_house_right","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_16_house_right.cgf",0,0,1.0757,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_16_int_b.cgf",29.5361,-22.1421,5.9089,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_16_int_e.cgf",30.9372,-21.3112,-0.9313,0,0,0,1,1,1},
{"objects/manmade/common_fixtures/fireplaces/stove_tiled_c.cgf",23.4764,-15.6565,6.1753,0,0,2.07694227,1,1,1},
{"objects/intermediates/elements/oriel_a.cgf",34.6152,-16.4415,6.0447,1.564895,-9.57442104e-07,2.09043226,0.96193,0.97051,0.9851},
{"objects/intermediates/elements/window_townhouse-o_100.cgf",32.6801,-13.1117,7.8232,1.57079755,7.06302138e-07,2.09570894,0.93148,0.87335,0.9848},
{"objects/intermediates/elements/window_townhouse-o_100.cgf",30.5061,-9.3476,7.8691,1.57079633,0,2.09570579,1,0.89976,1},
{"objects/intermediates/elements/window_townhouse-o_100.cgf",36.7616,-20.2255,7.7958,1.57079501,-0.000188934516,2.08751655,0.92493,0.86248,0.95327},
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/wallpaintings_townhall_radnicni16_b.cgf",37.75763,-29.87058,5.908,0,0,0,0.998701,0.998848,1},
{"objects/intermediates/elements/doorway_townhouse-i_100.cgf",33.3566,-14.22,0.0676,1.5724189,-7.97579859e-08,2.0958312,1,1.04001,1.09076},
{"objects/intermediates/elements/doorway_townhouse-i_100.cgf",23.7122,-19.854,0.0733,1.5724189,-7.97579859e-08,-1.04576145,1,1.04001,1.1093},
{"objects/intermediates/elements/doorway_townhouse-g_60.cgf",20.9454,-14.8852,7.3798,1.56724857,3.62760106e-08,-1.04964372,1,1,1.70023},
{"objects/intermediates/elements/doorway_townhouse-g_60.cgf",25.6559,-23.1061,7.3833,1.54239682,5.63776118e-07,-1.04964257,1,1,1.10662},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",19.5432,-16.4986,3.4796,1.57859612,8.82850392e-07,-1.04841395,1,1,1.01408},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",37.1574,-22.9458,3.4326,1.57241155,1.6350003e-07,-1.05130945,1,1,1.05164},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",29.8002,-10.2994,3.4324,1.57241155,1.6350003e-07,-1.05130945,1,1,1.12299},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",34.8503,-18.9477,3.4326,1.57241155,1.6350003e-07,-1.05130945,1,1,1.06509},
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/wallpaintings_townhall_radnicni16.cgf",37.75955,-29.86428,5.908,0,0,0,0.997995,0.998844,1},
})
addBuilding("radnicni_16_tower","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_16_clock.cgf",0,0,2.9389,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_16_tower.cgf",-39.0589,35.8626,1.0046,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_16_int_a.cgf",-8.1217,14.5515,-1.0025,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-n_100.cgf",2.0826,8.0255,10.0904,1.57084895,-7.01931398e-07,2.09664477,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/wallpaintings_townhall_radnicni16_a.cgf",-1.2922,5.98183,5.8369,0,0,0,0.997635,0.997635,1},
{"objects/intermediates/elements/doorway_townhouse-e_100_half-red.cgf",1.2294,9.7126,1.1382,1.55879948,7.73843741e-07,2.09193682,1,1,1.10729},
{"objects/intermediates/elements/window_townhouse-g_100_noglass.cgf",-2.4566,2.161,22.4379,1.57079633,0,-0.262147677,1,1,1},
{"objects/intermediates/elements/window_townhouse-g_100_noglass.cgf",-3.3314,9.5721,22.4379,1.57079806,9.98701619e-07,-2.61649518,1,1,1},
{"objects/intermediates/elements/window_townhouse-g_100_noglass.cgf",2.498,5.0174,22.4379,1.57079943,-5.96607819e-07,1.30689826,1,1,1},
{"objects/intermediates/elements/window_townhouse-g_100_noglass.cgf",-0.3024,9.8995,22.4379,1.57079633,0,2.88371808,1,1,1},
{"objects/intermediates/elements/window_townhouse-g_100_noglass.cgf",-5.2835,7.054,22.4379,1.57079831,2.68359987e-07,-1.83996819,1,1,1},
{"objects/intermediates/elements/window_townhouse-g_100_noglass.cgf",0.6092,2.5233,22.4379,1.57079806,1.00010193e-06,0.523481037,1,1,1},
{"objects/intermediates/elements/window_townhouse-g_100_noglass.cgf",2.0937,8.0274,22.4379,1.57079633,0,2.09359978,1,1,1},
{"objects/intermediates/elements/window_townhouse-g_100_noglass.cgf",-4.8638,4.0225,22.4379,1.57079633,0,-1.03747656,1,1,1},
{"objects/intermediates/elements/window_townhouse-h_100.cgf",2.0927,8.0157,16.7323,1.57079633,0,2.09359978,1,1,1},
{"objects/intermediates/elements/window_townhouse-h_100.cgf",0.594,2.5328,16.7213,1.57079633,0,0.522806278,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",-4.8169,3.9386,4.1014,1.57079633,0,-1.04143946,1,1,1.03103},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",0.6324,2.5525,13.3754,1.57002008,-1.67380025e-07,0.511619739,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",0.6755,2.5137,4.4883,1.57002317,4.84610245e-07,0.511618371,1,1,1.02},
})
addBuilding("radnicni_17_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_17_house.cgf",0,0,2.0087,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-a_bars_b.cgf",9.8788,26.2317,1.703,1.57079703,-1.22474512e-06,2.09439422,1,1,1},
{"objects/intermediates/elements/window_townhouse-a_bars_b.cgf",15.7506,16.0017,1.7125,1.57079703,-1.22474512e-06,2.09439422,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-i_60.cgf",3.3242,37.6668,0.065,1.57079633,0,2.09143902,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-i_60.cgf",27.1943,-3.961,0.065,1.57079633,0,2.09143902,1,1,1},
{"objects/intermediates/elements/window_townhouse-a_60.cgf",15.7775,15.9501,1.7258,1.57079633,0,2.09143902,1,1,1},
{"objects/intermediates/elements/window_townhouse-a_60.cgf",9.8875,26.2219,1.7258,1.57079633,0,2.09143902,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",3.6541,23.8139,1.2096,1.5707951,-7.02447855e-07,2.10199466,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",9.6872,13.4595,1.1856,1.5707951,-7.02447855e-07,2.10199466,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_60.cgf",8.678,28.3311,1.5168,1.57079633,0,2.09143902,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_60.cgf",14.6253,17.9594,1.5168,1.57079633,0,2.09143902,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_60.cgf",20.6369,7.4756,1.5168,1.57079633,0,2.09143902,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_60.cgf",5.6657,33.5844,1.5168,1.57079633,0,2.09143902,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_60.cgf",23.7051,2.1249,1.5168,1.57079633,0,2.09143902,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_60.cgf",11.6863,23.0848,1.5168,1.57079633,0,2.09143902,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_60.cgf",17.6934,12.6042,1.5168,1.57079633,0,2.09143902,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",8.7612,26.9674,3.472,1.57079633,0,-1.05015363,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",14.6883,16.6424,3.472,1.57079633,0,-1.05015363,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",17.7531,11.2975,3.472,1.57079633,0,-1.05015363,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",23.6508,1.0123,3.472,1.57079633,0,-1.05015363,1,1,1},
})
addBuilding("radnicni_18_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_18_house.cgf",0,0,1.2879,0,0,0,1,1,1},
{"objects/characters/assets/doors/lvl4_doors_townhouse_j_doorway.cgf",-0.1149,44.1355,0.1742,0,0,-1.09117939,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",0.6048,43.4082,6.687,1.57079633,0,2.04973666,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-0.7714,46.0584,6.687,1.57079633,0,2.04973666,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-2.1863,48.7832,6.687,1.57079633,0,2.04973666,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-11.0846,47.8064,6.687,1.57079633,0,-2.67421255,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-6.2644,50.239,6.687,1.57079633,0,-2.67421255,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-j_60.cgf",0.3875,43.8266,0.1901,1.57079633,0,2.04973666,1,1,1},
{"objects/intermediates/elements/window_townhouse-h_60.cgf",-1.4458,47.3571,2.0062,1.57079633,0,2.04973666,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-6.2142,50.2308,1.809,1.57079633,0,-2.66540402,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-11.494,47.5076,1.809,1.57079633,0,-2.66540402,1,1,1},
})
addBuilding("radnicni_19_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_19_house.cgf",0,0,0.5143,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_25.cgf",-14.2202,30.9274,7.1061,1.57079633,0,0.416584059,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-22.006,42.7328,8.066,1.57454284,-1.81960165e-08,-2.67689437,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-23.7307,41.8613,6.4529,1.57454284,-1.81960165e-08,-2.67689437,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-20.2414,43.6106,6.4529,1.57454284,-1.81960165e-08,-2.67689437,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_60.cgf",-20.7191,42.7418,1.4625,1.57079633,0,-2.67527935,1,1,1},
{"objects/intermediates/elements/window_townhouse-p_60.cgf",-23.546,41.3189,1.7523,1.57079633,0,-2.67527935,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-28.0966,39.0284,6.918,1.57079633,0,-2.67527935,1,1,1},
})
addBuilding("radnicni_20_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_20_house.cgf",0,0,0.5397,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",-37.1187,30.9834,1.6,1.57287047,2.44080282e-07,-1.16716347,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",-40.1177,32.9026,6.9518,1.57079633,0,-2.67618015,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",-33.843,36.1333,6.9518,1.5707977,-3.38012167e-07,-2.658899,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",-41.5867,28.2386,6.9518,1.57079633,0,-1.15817959,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",-39.76,24.1357,6.9518,1.57079633,0,-1.15817959,1,1,1},
{"objects/intermediates/elements/window_townhouse-h_60.cgf",-34.731,25.3905,2.0901,1.57545374,-5.85005969e-07,-1.16716385,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-39.9763,24.6299,10.7734,1.57079633,0,-1.15817959,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-41.3679,27.8089,10.7734,1.57079633,0,-1.15817959,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-34.958,35.5193,3.5762,1.57228427,3.81996198e-07,-2.66229162,1,1,1},
})
addBuilding("radnicni_22_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_22_house.cgf",0,0,0.0292,0,0,0,1,1,1},
{"objects/intermediates/elements/outhouse_castle_a_60.cgf",18.9017,11.7169,6.2106,1.57079633,0,1.96133564,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-0.8496,1.9667,7.0504,1.57079633,0,-1.17269477,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",0.6686,-1.6432,7.0504,1.57079633,0,-1.17269477,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",3.8184,3.6027,1.7097,1.57079633,0,-1.17269477,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",-0.0289,0.0151,11.1136,1.57079633,0,-1.17163966,1,1,1},
{"objects/intermediates/elements/window_townhouse-h_60.cgf",5.5329,-0.4742,1.5296,1.57079633,0,-1.17269477,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_60.cgf",19.4891,10.2978,1.4625,1.57079633,0,1.96240801,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",20.7568,5.6518,5.1017,1.57079633,0,-1.17918464,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",19.3711,9.0075,5.1017,1.57079633,0,-1.17918464,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",20.0757,7.301,7.5222,1.57079633,0,-1.17918464,1,1,1},
})
addBuilding("radnicni_23_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_23_house.cgf",0,0,0.0093,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-1.7162,1.8814,7.0239,1.57079633,0,-1.17402051,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",0.1982,-2.6876,7.0239,1.57079633,0,-1.17402051,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-i_60.cgf",2.4222,4.6569,0.065,1.57079633,0,-1.1598286,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",19.4348,8.2417,6.9792,1.57079633,0,1.96285437,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",17.8537,12.0655,6.8777,1.57079633,0,1.96285437,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",18.2074,11.0954,1.7091,1.57079633,0,1.97681555,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",4.8456,-1.0035,1.3399,1.57079633,0,-1.17402051,0.72605,0.72605,0.72605},
{"objects/intermediates/elements/doorway_townhouse-c_150.cgf",20.7761,4.9975,4.3893,1.5707975,7.8607254e-07,1.96285359,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-0.1304,-1.9225,10.6425,1.57079633,0,-1.17873828,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-1.3991,1.1459,10.6425,1.57079633,0,-1.17873828,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-0.7896,-0.3283,13.0189,1.57079633,0,-1.17873828,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",20.1805,6.4382,10.6329,1.57079437,3.89549961e-07,1.96285241,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",18.7458,9.782,10.6329,1.57079437,3.89549961e-07,1.96285241,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",18.8776,9.5366,2.53,1.57079633,0,1.97681319,1,1,1},
{"objects/intermediates/elements/window_townhouse-j.cgf",-0.7834,-0.3446,7.4961,1.57079555,1.18300236e-06,-1.15983133,1,1,1},
})
addBuilding("radnicni_27_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_27_house_a.cgf",0,0,0.5812,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_27_house_c.cgf",0,0,0.5812,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/radnicni/radnicni_27_house_b.cgf",0,0,0.5812,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-a_100.cgf",-4.5176,-46.8359,1.7745,1.57079633,0,-1.21272255,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_25.cgf",18.4501,-29.3376,6.839,1.57079943,6.15233698e-07,-2.60590297,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",16.2804,-45.3421,6.6815,1.57079633,0,0.267012702,1,1,1},
{"objects/intermediates/elements/window_townhouse-g_100.cgf",13.2241,-46.2305,7.0268,1.57079773,-1.88244032e-07,0.267009711,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",10.408,-34.0238,6.3005,1.57079186,-2.61707749e-07,-2.61519777,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_60.cgf",-5.9166,-43.1036,1.4572,1.56938483,8.85309025e-07,-1.21198939,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",5.6733,-48.3167,6.3275,1.57079773,-1.88245961e-07,0.267012514,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_60.cgf",8.9852,-47.3718,1.6813,1.57079773,-1.88244032e-07,0.267009711,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-10.8199,-44.9886,6.3838,1.57079633,0,-1.17100502,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-5.6395,-50.168,6.3698,1.54237003,-4.52894327e-07,0.160540628,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-9.2683,-48.6605,6.3838,1.57079633,0,-1.17100502,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",21.7104,-30.86,3.3396,1.57079439,5.10895799e-07,2.08741832,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-0.5696,-49.347,6.3698,1.54237003,-4.52894327e-07,0.160540628,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_60.cgf",19.3699,-44.0177,2.0461,1.57079633,0,0.492148393,1,1,1},
{"objects/intermediates/elements/window_townhouse-p_60.cgf",22.6987,-32.5153,9.7552,1.5661827,4.84683379e-07,2.07484221,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",23.1,-42,2.6696,1.5707977,-3.44496049e-07,0.492142562,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",2.2357,-48.8474,2.5697,1.57079633,0,0.0862711554,1,1,1},
})
addBuilding("small_roof_to_ground_house_b","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/wooden/small_roof_to_ground_house_b.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_f.cgf",-0.0651,-2.6361,0.4046,1.57079633,0,-0,1,1.06724,1.03},
{"objects/intermediates/elements/window_timber_f_small.cgf",-0.053,3.1445,1.9758,-1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",-2.0255,-0.2623,1.0742,-1.57095271,-0.021837436,1.57073903,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",1.9837,-0.2623,1.0742,-1.57095271,-0.021837436,-1.57085362,1,1,1},
})
addBuilding("tarmark_01_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/tarmark/tarmark_01_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/window_roof_a.cgf",-44.486,15.133,14.6899,-0.979654604,1.06210797e-06,1.57030535,0.80523,0.80523,0.80523},
{"objects/intermediates/elements/window_roof_a.cgf",-44.489,9.1141,14.6899,-0.979654604,1.06210797e-06,1.57030535,0.80523,0.80523,0.80523},
{"objects/intermediates/elements/doorway_townhouse-k_100.cgf",-43.4232,17.902,3.971,1.57079633,0,3.08923245,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_100.cgf",-39.6047,-9.0703,3.164,1.57079633,0,-0.304286458,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-c_100.cgf",-46.6711,6.4025,3.3779,1.57079633,0,-1.53589057,1,1,1},
{"objects/intermediates/elements/window_townhouse-h_100.cgf",-46.8389,11.2057,5.3771,1.57079633,0,-1.53589057,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_100.cgf",-39.1977,17.681,3.6252,1.57079774,3.70259887e-08,3.08922401,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-43.3463,-7.8955,3.9957,1.57079633,0,-0.304286458,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-46.3107,-3.9316,3.9957,1.57079731,-1.01730039e-06,-1.53588955,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-46.464,0.4573,3.9957,1.57079731,-1.01730039e-06,-1.53588955,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-43.8884,17.7761,8.8603,1.57079633,0,3.08926646,1.27211,1.41102,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-38.0007,17.4714,8.8603,1.57079633,0,3.08926646,1.27211,1.41102,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-46.6149,8.9932,8.8582,1.57079633,0,-1.53585654,1.30439,1.41102,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-46.8202,14.8666,8.8582,1.57079633,0,-1.53585654,1.31011,1.41102,1},
})
addBuilding("tarmark_03_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/tarmark/tarmark_03_house.cgf",0,0,0.5045,0,0,3.01941871,1,1,1},
{"objects/intermediates/elements/chimney_b.cgf",2.0984,-9.4859,12.706,-0.0349061628,7.67438317e-07,-1.72787598,1.28,1.28,1.28},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",0.1056,10.8191,1.0381,0,0,3.05432695,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",-3.7209,-18.21,0.0571,0,0,-0.0872657079,1,1,1},
{"objects/intermediates/elements/window_townhouse-a_100.cgf",3.916,10.6171,2.1012,1.57079633,0,3.01941916,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100_half-red.cgf",-0.4336,11.1511,2.1123,1.57079633,0,3.01942763,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100_half-red.cgf",-3.1541,-18.5402,1.125,1.57079633,0,-0.12216502,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",-3.7743,-18.4563,6.1271,1.57079633,0,-0.12217349,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",-1.6422,11.7026,6.0029,1.57079633,0,3.01941916,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",-5.9197,-15.4743,6.1271,1.57079536,-1.02753122e-06,-1.62664656,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",2.5779,10.5315,6.3995,1.57079633,0,-0.122170667,0.77127,0.77127,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",5.2882,10.1987,6.3951,1.57079633,0,-0.122170667,0.76816,0.76816,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",3.9749,10.3599,8.0053,1.57079633,0,-0.122170667,0.76551,0.76551,1},
})
addBuilding("tarmark_05_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/tarmark/tarmark_05_house.cgf",0,0,0.4498,0,0,0,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",6.333,-9.2268,0.0239,0,0,-0.139625402,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",3.9768,8.0762,0.0239,0,0,3.00196725,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_100.cgf",6.879,-9.5307,1.4626,1.57079492,-9.8649951e-08,-0.139625524,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_100.cgf",3.4143,8.427,1.4626,1.57079492,-9.8649951e-08,3.00196713,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",7.6725,12.8772,6.5077,1.57079633,0,3.00196703,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",10.4524,12.4865,6.5077,1.57079633,0,3.00196703,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",2.2881,13.6339,6.5077,1.57079633,0,3.00196703,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",5.0676,13.2432,6.5077,1.57079633,0,3.00196703,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",2.4851,-8.9241,6.1341,1.57079774,9.8649951e-08,-0.139625524,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",7.2817,-9.5982,6.1341,1.57079774,9.8649951e-08,-0.139625524,1,1,1},
{"objects/intermediates/elements/window_townhouse-p_100.cgf",7.7033,7.8243,1.8156,1.57079774,9.8649951e-08,3.00196713,1,1,1},
})
addBuilding("tarmark_07","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/tarmark/tarmark_07_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/chimney_b.cgf",-3.1999,3.0688,13.7519,0,0,1.43659002,1,1,1.17132},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_right.cgf",-3.0425,5.9458,-0.0014,4.84095289e-06,-0.00431632861,3.01509002,1.15239,1.15239,1.15239},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",6.8994,6.7626,6.478,1.5725787,-0.0010237126,1.43883661,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",6.3315,2.6426,6.4738,1.5725787,-0.0010237126,1.43883661,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",4.6343,10.1792,6.5571,1.57257796,-0.00102477809,3.0213719,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",1.4419,10.5744,6.557,1.58140378,-7.54956123e-07,3.02594573,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-1.765,11.0106,6.5564,1.57288693,-0.00113418023,3.00922051,1,1,1},
{"objects/intermediates/elements/window_castle_f_100.cgf",5.2694,-5.5765,3.2582,1.56891511,3.52879761e-08,1.45382164,1,1,1},
{"objects/intermediates/elements/window_castle_f_100.cgf",4.864,-8.4286,3.2581,1.56891511,3.52879761e-08,1.45382164,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_100.cgf",-2.0976,6.1356,1.5157,1.58006538,1.87343836e-07,3.00535088,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_100.cgf",1.4298,5.6788,3.4345,1.55587641,3.23540071e-07,3.01282506,0.7878,0.7878,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",2.7749,5.5167,1.8962,1.63069678,-7.52186024e-07,3.0173811,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",6.7655,6.7325,10.1309,1.57080032,2.38136132e-07,1.45165785,1.08903,1.08903,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",6.016,0.9987,10.1259,1.57080032,2.38136132e-07,1.45165785,1.08903,1.08903,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",2.4497,-3.5435,10.1101,1.57080056,2.52582046e-07,-0.119138756,1.08903,1.08903,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-3.2969,-2.7835,10.1101,1.57080056,2.52582046e-07,-0.119138756,1.08903,1.08903,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",4.168,10.0966,10.2231,1.57080056,2.52582046e-07,3.0224539,1.08903,1.08903,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-1.5575,10.8482,10.2231,1.57080056,2.52582046e-07,3.0224539,1.09734,1.09734,1},
})
addBuilding("tarmark_08","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/tarmark/tarmark_08_house.cgf",0,0,3.4836,0,0,0,1,1,1},
{"objects/intermediates/elements/toilet_notoilet_castle.cgf",-3.0841,-7.5085,5.4583,1.56930909,0.00135984926,-0.118210488,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors.cgf",2.6494,6.5415,1.1394,0.00664080511,-7.41488051e-07,3.01765466,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-1.5381,7.4093,2.7895,1.56515735,-7.36395435e-07,3.01183193,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",3.2678,6.772,7.6843,1.56515735,-7.36395435e-07,3.01183193,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-1.176,7.3434,7.6843,1.56515735,-7.36395435e-07,3.01183193,1,1,1},
{"objects/intermediates/elements/window_townhouse-g_100_noglass.cgf",4.5092,-2.2532,7.2716,1.59009204,1.26557173e-06,1.44443743,0.60013,0.60013,1},
{"objects/intermediates/elements/window_townhouse-g_100_noglass.cgf",4.278,-3.9045,7.2113,1.59009204,1.26557173e-06,1.44443743,0.68692,0.68692,1},
{"objects/intermediates/elements/window_townhouse-g_100_noglass.cgf",4.0535,-5.6158,7.1991,1.59009204,1.26557173e-06,1.44443743,0.60013,0.60013,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",7.7955,6.1196,1.8436,1.56658002,-1.69415949e-07,3.02136135,1.15053,1.15053,1.08628},
{"objects/intermediates/elements/doorway_townhouse-a_150.cgf",2.4009,6.8972,2.6699,1.57743752,-2.51734085e-07,3.0176544,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",5.3819,2.9433,7.2309,1.57762479,6.52069733e-07,1.44046938,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",1.2635,-8.0996,7.5627,1.57762447,5.71563826e-07,-0.130327881,1,1,1},
{"objects/intermediates/elements/window_townhouse-h_100.cgf",-5.3005,-1.2888,8.1496,1.57601343,-1.17303122e-06,-1.6884886,1.35632,1.35632,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",4.846,-1.1148,3.3467,1.59007557,3.51570122e-07,1.43725089,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-5.1169,0.1798,3.3487,1.59007557,3.51570122e-07,-1.70434176,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-1.1119,-8.0866,11.5389,1.57079774,9.41620406e-08,-0.133263795,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-5.4644,-0.156,11.5389,1.57079633,0,-1.7040609,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-2.0524,7.7407,11.5389,1.57079774,9.41620406e-08,3.00832886,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",5.5949,4.3146,11.539,1.57079633,0,-1.7040609,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",0.8929,7.3564,11.5389,1.57079774,9.41620406e-08,3.00832886,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",3.8184,6.9763,11.5389,1.57079774,9.41620406e-08,3.00832886,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-6.1485,-4.952,11.5389,1.57079633,0,-1.7040609,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",4.856,-1.5395,11.539,1.57079633,0,-1.7040609,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",4.2737,-6.3492,11.539,1.57079633,0,-1.7040609,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",5.2213,1.3567,11.539,1.57079633,0,-1.7040609,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-5.0619,2.7353,11.5389,1.57079633,0,-1.7040609,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",1.8333,-8.471,11.5389,1.57079774,9.41620406e-08,-0.133263795,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-4.0374,-7.7066,11.5389,1.57079774,9.41620406e-08,-0.133263795,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-4.666,5.6535,11.5389,1.57079633,0,-1.7040609,1,1,1},
})
addBuilding("tarmark_09","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/tarmark/tarmark_09_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",0.5932,-7.4621,10.7195,1.56655572,9.96784258e-07,-0.0969485942,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",2.6726,6.9644,10.7994,1.56655395,6.72072514e-07,3.00713226,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",4.8964,-3.5652,10.7285,1.57889213,0.000255860408,1.55008282,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-5.1031,4.7036,10.785,1.56655574,1.19008036e-07,-1.70525692,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",5.2204,3.3054,10.7256,1.5799643,0.000805753777,1.51071234,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-1.5858,7.5405,10.7994,1.56655395,6.72072514e-07,3.00713226,1,1,1},
{"objects/intermediates/elements/window_vlasska-c.cgf",-1.569,7.5323,6.817,1.56830862,-7.3491192e-07,3.022689,1,1,1},
{"objects/intermediates/elements/window_vlasska-c.cgf",2.3944,7.0008,6.8169,1.56830708,-3.29846026e-07,3.00373192,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",-3.3271,-7.0983,6.0872,1.56671689,1.09296043e-07,-0.099828584,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",-5.074,5.188,6.1007,1.56671711,-3.80439888e-08,-1.70525585,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_100.cgf",-0.332,0.3198,1.5608,1.57355744,-2.62714096e-07,3.00748823,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",5.1789,-5.3262,14.5874,1.57079534,-1.01455791e-06,1.54146428,0.80326,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-6.1458,-0.9029,14.5874,1.57079633,0,-1.7028923,0.80326,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-1.8529,-7.4389,14.5874,1.57079491,-7.12239897e-08,-0.100768569,0.80326,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",3.681,7.0605,14.5874,1.57079633,0,3.00949676,0.80326,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-5.7218,2.2336,14.5874,1.57079633,0,-1.7028923,0.80326,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",1.3682,-7.7689,14.5874,1.57079633,0,-0.112866076,0.80326,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",2.9352,-7.9543,14.5874,1.57079633,0,-0.112866076,0.80326,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",5.5014,3.9626,14.5874,1.57079633,0,1.53769681,0.80326,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-5.0536,-7.1158,14.5874,1.57079491,-7.12239897e-08,-0.100768569,0.80326,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-2.7576,7.9092,14.5874,1.57079633,0,3.00949676,0.80326,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-5.3083,5.3241,14.5874,1.57079633,0,-1.7028923,0.80326,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",5.3791,0.8513,14.5874,1.57079633,0,1.53769681,0.80326,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-6.5977,-4.0496,14.5874,1.57079633,0,-1.7028923,0.80326,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",0.4596,7.4857,14.5874,1.57079633,0,3.00949676,0.80326,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",5.2766,-2.2453,14.5874,1.57079633,0,1.53769681,0.80326,1,1},
})
addBuilding("tarmark_10","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/tarmark/tarmark_10_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/chimney_b.cgf",2.6858,-5.5196,14.3117,0,-0,-1.62346915,1.32148,1.08677,1.32513},
{"objects/intermediates/elements/window_townhouse-o_100.cgf",-5.0481,1.691,2.2354,1.55343982,4.18399781e-07,-1.60324497,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-4.849,4.7243,7.7726,1.58178674,-3.88300047e-07,-1.6022091,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-5.0446,-0.6808,7.7726,1.58178674,-3.88300047e-07,-1.6022091,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",1.898,8.2894,1.7783,1.56673947,2.5691969e-07,3.09988441,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-1.7885,12.4548,7.7726,1.56673986,-7.52640205e-08,3.11017737,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-5.226,-4.163,2.2562,1.56026159,-0.000675512824,-1.60220249,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",2.7312,12.3128,7.7726,1.56673986,-7.52640205e-08,3.11017737,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",-1.1775,8.115,-0.0037,0.0104071865,-2.42880004e-08,3.11200117,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100_half-red.cgf",-1.8935,8.4546,1.341,1.56834222,0.000188377082,3.09799013,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",-1.7035,12.4403,4.9924,1.48876552,-0.000585852778,3.10793413,0.67747,0.67652,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-0.4795,-12.6484,11.4852,1.55737606,-8.88496536e-07,-0.0355418624,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",0.7878,12.3338,11.3014,1.55737606,-8.88496536e-07,3.10605079,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-3.3828,-12.5262,11.4852,1.55737606,-8.88496536e-07,-0.0355418624,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-2.0568,12.4349,11.3014,1.55737606,-8.88496536e-07,3.10605079,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-4.6454,10.3208,11.2984,1.56865444,0.000527161072,-1.61747214,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-4.9309,3.3704,11.2907,1.59857991,0.0019245426,-1.61743634,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-5.2446,-4.9729,11.2925,1.59148235,0.00166540339,-1.60792824,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",2.4204,-12.7667,11.4852,1.55737748,-8.63197309e-07,-0.0355418374,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",3.2688,12.2455,11.3014,1.55737748,-8.63197309e-07,3.10605082,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",-2.9707,-12.5772,7.8423,1.56623724,7.15292261e-07,-0.043117176,1.0944,1.17616,0.99999},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",2.0731,-12.7799,7.8423,1.56623783,1.03093079e-06,-0.0287109957,1.0944,1.17616,0.99999},
{"objects/intermediates/elements/window_halftimber_d.cgf",0.0309,12.3551,14.8033,1.57079633,0,3.10578849,1.20455,1,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-4.151,-0.1889,15.0974,1.57079633,0,-1.60660027,1.22106,0.70312,0.34015},
{"objects/intermediates/elements/window_halftimber_d.cgf",-3.8612,6.9235,15.1489,1.57079633,0,-1.60660027,1.22106,0.70312,0.34015},
{"objects/intermediates/elements/window_halftimber_d.cgf",-4.2988,-6.9765,15.1489,1.57079633,0,-1.60660027,1.22106,0.70312,0.34015},
{"objects/intermediates/elements/window_halftimber_d.cgf",0.8238,12.3267,14.8033,1.57079633,0,3.10578849,1.20455,1,1},
})
addBuilding("tarmark_11","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/tarmark/tarmark_11_house.cgf",0,0,0.3293,0,0,0,1,1,1},
{"objects/intermediates/elements/chimney_b.cgf",-0.3834,1.3193,15.0589,0,-0,-1.65806264,1,1,1.36802},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",0.2421,7.1942,6.7083,1.57121853,3.38307964e-07,3.0193313,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-3.7894,7.6896,6.7083,1.57121853,3.38307964e-07,3.0193313,1,1,1},
{"objects/intermediates/elements/window_townhouse-a_100.cgf",0.5872,3.7256,1.1533,1.57855849,-4.94122495e-07,3.11074577,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_100.cgf",-4.0139,3.8717,1.6001,1.5812033,-1.78925906e-07,3.11200159,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",4.9661,6.5864,10.2523,1.56996886,-3.08119824e-07,3.01771606,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",7.2259,3.1677,10.2497,1.56996919,6.20746363e-07,1.53602556,1,1,1},
{"objects/intermediates/elements/window_townhouse-h_100.cgf",2.7726,-11.3724,7.0655,1.57819352,1.17249622e-06,1.53478814,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",0.9711,-18.0483,1.1819,1.56685241,1.2815596e-07,-0.116899184,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_100.cgf",2.7311,-10.776,1.6219,1.58623645,-1.21234004e-07,1.54840219,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",2.8908,-7.8282,6.263,1.57464266,-8.36228765e-07,1.54523157,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",4.1185,6.7265,6.2311,1.57464233,-9.69855835e-07,3.02657188,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",2.6588,-14.4506,6.2632,1.57464266,-8.36228765e-07,1.54523157,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",7.1875,2.0635,6.2474,1.57464266,-8.36228765e-07,1.54523157,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",2.9827,-4.2374,6.263,1.57464266,-8.36228765e-07,1.54523157,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",3.6661,-1.7872,11.0093,1.57692416,-5.45731855e-07,0.00756326498,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",3.6659,-1.7627,6.9974,1.57692416,-5.45731855e-07,0.00756326498,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",2.8811,-7.3026,3.0367,1.57853633,-3.47516311e-07,1.53910175,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",2.9778,-4.2531,3.0367,1.57853633,-3.47516311e-07,1.53910175,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",2.6337,-15.1062,3.0367,1.57853633,-3.47516311e-07,1.53910175,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",0.0571,7.1707,10.8214,1.57079491,-8.23960247e-08,3.02500107,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",4.5769,-1.9618,14.6276,1.57079491,-9.84000306e-10,-0.00139158647,0.91369,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",7.4176,1.1162,14.6276,1.57079531,9.86435464e-07,1.54384852,0.91369,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",4.7939,6.8401,14.6276,1.57079492,-8.47118971e-08,3.02172011,0.91369,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-4.2959,7.6805,10.8214,1.57079491,-8.23960247e-08,3.02500107,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",7.4798,3.4225,14.6276,1.57079531,9.86435464e-07,1.54384852,0.91369,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-2.9707,7.5253,13.8952,1.57079774,8.44699572e-08,3.02206292,0.80398,0.82196,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-1.2584,7.3196,13.8952,1.57079774,8.44699572e-08,3.02206292,0.80398,0.82196,1},
})
addBuilding("tarmark_12","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/tarmark/tarmark_12_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors.cgf",-4.5312,-10.5252,0.3005,0.0031634755,8.20632782e-07,-0.118178962,1.38526,1.38526,1.17},
{"objects/manmade/common_fixtures/doors/gate_a_doors.cgf",-2.5978,5.4419,0.2874,-0.0031634755,-8.20632782e-07,3.02341369,1.75291,1.75291,1.48052},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-1.4196,10.8912,6.886,1.57007964,5.10232356e-07,3.03245734,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-3.9609,-10.9827,6.9027,1.57007964,5.10232356e-07,-0.109135318,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-5.197,8.3917,7.0272,1.57007827,-1.63589998e-07,-1.67993149,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",1.1336,-11.5903,6.898,1.57007922,7.2197342e-07,-0.128236768,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-5.8542,2.6529,7.0272,1.57007827,-1.63589998e-07,-1.67993149,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",3.6835,10.3623,6.8907,1.57007964,5.10232356e-07,3.03245734,1,1,1},
{"objects/intermediates/elements/window_townhouse-a_100.cgf",2.9472,5.1406,2.0607,1.56785112,-5.56416028e-07,3.00858953,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100_half-red.cgf",-6.2393,-0.8818,1.4681,1.57676837,8.68719937e-08,-1.68676381,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_100.cgf",-4.5526,-10.8952,2.2086,1.56763287,-1.41152125e-07,-0.118178419,1.18398,1.18398,1},
{"objects/intermediates/elements/doorway_townhouse-a_100.cgf",-2.6007,5.8332,2.2097,1.56763287,-1.41152125e-07,3.02341424,1.18398,1.18398,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-6.9094,-6.8856,3.2719,1.57541605,-7.76080173e-08,-1.67861384,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60-beige.cgf",-0.6906,10.8053,10.8073,1.56986743,-8.62249033e-07,3.03921114,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60-beige.cgf",2.9531,10.4405,10.8714,1.56986743,-8.62249033e-07,3.03921114,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60-beige.cgf",-6.6161,-4.1537,7.1281,1.56986709,4.53215956e-07,-1.67317704,1,1,1},
})
addBuilding("tarmark_14","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/tarmark/tarmark_14_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors.cgf",-5.3555,-11.5124,0.1281,-0.00316166495,-2.64538027e-07,-0.139447137,1.05,1.05,1.05},
{"objects/manmade/common_fixtures/doors/gate_b_doors.cgf",-3.7605,4.7241,0.1952,-0.00316171299,3.4966417e-07,3.07601481,1.06,1.06,1.06},
{"objects/intermediates/elements/toilet_castle_smallwindow.cgf",-0.5054,-12.5289,4.2977,1.5692129,-4.12522293e-07,-0.138172579,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-k_100.cgf",-3.9575,5.0906,2.0475,1.56763387,-4.34912419e-07,3.07601644,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-k_100.cgf",-5.3983,-11.8786,1.9951,1.56763492,3.72535833e-07,-0.139447077,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-3.5112,9.7634,6.7202,1.57075804,6.90956195e-07,3.02980875,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",1.114,9.2811,6.7202,1.57075804,6.90956195e-07,3.02980875,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",-5.3613,-11.8313,6.2508,1.5704207,4.68787923e-07,-0.1331447,1,1,1},
{"objects/intermediates/elements/niche_a.cgf",3.5312,8.2111,6.0529,1.56953499,4.61806288e-07,1.52554144,1,1,1},
})
addBuilding("tarmark_16","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/tarmark/tarmark_16_house.cgf",0,0,1.0449,0,0,0,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_v2.cgf",-0.8235,10.0864,10.4098,-0.000570003171,-3.04811718e-07,-3.13564465,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors.cgf",4.3069,8.2581,-0.0109,-0.000570003171,-3.04811718e-07,-3.13564465,1.09,1.09,1.09},
{"objects/manmade/common_fixtures/doors/gate_b_doors.cgf",-3.8674,10.2214,1.1141,-0.000570003171,-3.04811718e-07,-3.13564465,1.09,1.09,1.09},
{"objects/manmade/common_fixtures/doors/gate_b_doors.cgf",2.8323,-11.0251,5.1505,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-n_150.cgf",4.1127,10.6976,7.7407,1.57022639,-1.1333964e-06,-3.13564446,1,1,1},
{"objects/intermediates/elements/window_townhouse-n_150.cgf",-0.6352,10.6703,7.7407,1.57022639,-1.1333964e-06,-3.13564446,1,1,1},
{"objects/intermediates/elements/window_townhouse-n_150.cgf",1.7074,10.6838,7.7407,1.57022639,-1.1333964e-06,-3.13564446,1,1,1},
{"objects/intermediates/elements/doorway_cellar_a_200.cgf",3.6502,10.3058,1.5296,1.56673457,5.70219306e-08,-3.12554821,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-k_100.cgf",-3.9581,10.6252,2.8807,1.57059693,1.03832309e-06,-3.13117834,1,1,1},
{"objects/intermediates/elements/window_townhouse-a_100.cgf",-0.1606,10.2606,2.5883,1.57019528,1.61265918e-07,-3.13635016,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",2.6394,-11.4159,6.9873,1.57151899,-8.05611964e-07,-0.00168432892,1,1,1},
{"objects/intermediates/elements/window_castle_d.cgf",-4.1334,10.6206,7.4357,1.57022215,1.47592106e-07,-3.13122642,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-4.4068,-11.3798,8.1249,1.54025373,-5.68902433e-07,-0.00346380727,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",3.8127,-11.4183,3.3806,1.57011749,-5.00819437e-08,-0.0126473898,1,1,1},
})
addBuilding("tarmark_18_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/tarmark/tarmark_18_house.cgf",0,0,0.021,0,0,0,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",1.3334,-11.2082,-0.01,0,0,0.0267027899,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",2.5361,10.3054,-0.01,0,-0,-3.11488986,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-2.7849,11.0486,6.8348,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",0.3683,11.0483,6.8348,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",3.5215,11.0486,6.8348,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-a_100.cgf",-1.9221,10.56,1.2971,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-f_100.cgf",1.9443,-11.4582,1.1601,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-f_100.cgf",1.9445,10.5476,1.1601,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",-2.7899,-11.4627,6.2901,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",0.3604,-11.4629,6.2901,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-b.cgf",3.5176,-11.4624,6.2901,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-1.9209,-11.4614,1.7574,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-1.4958,11.0486,10.5792,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",1.9951,11.0486,10.5792,1.57079633,0,3.14159265,1,1,1},
})
addBuilding("tarmark_19_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/tarmark/tarmark_19_house.cgf",0,0,3.5014,0,0,0,1,1,1},
{"objects/intermediates/elements/oriel_kh_a.cgf",4.9202,0.6055,2.9632,1.5707957,1.2656285e-06,2.21656795,1.1,1.2,1.25},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",-0.4902,2.0977,-0.01,0,0,3.05502359,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",5.7119,-11.5771,-0.01,0,0,1.57149495,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",5.9075,-3.5901,6.6376,1.57079633,0,1.57603234,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",5.9349,-8.8208,6.6376,1.57079633,0,1.57603234,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/tarmark/wallpainting_tarmark_19.cgf",0,0,3.5014,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_shutters_open.cgf",-2.2488,-18.8372,6.5877,1.57079633,-0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_100.cgf",-1.1846,2.3884,1.4676,1.57079491,-6.78519906e-08,3.04559859,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_100.cgf",5.9462,-10.9707,1.4676,1.57079633,0,1.57603234,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-1.6257,2.1238,5.7615,1.57079491,-6.78519906e-08,3.04559859,0.71593,0.71593,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-3.5724,2.3115,5.7615,1.57079491,-6.78519906e-08,3.04559859,0.71593,0.71593,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",0.4587,1.9233,5.7615,1.57079491,-6.78519906e-08,3.04559859,0.71593,0.71593,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-4.146,2.6738,2.1696,1.57079491,-6.78519906e-08,3.04559859,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",5.9707,-15.6714,1.6746,1.57079633,0,1.57603234,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",5.9181,-5.6514,1.6746,1.57079633,0,1.57603234,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-2.0554,-19.1138,2.1829,1.57079633,0,0.00523542724,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",-2.623,2.5574,10.6127,1.57079491,-6.78519906e-08,3.04559859,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",1.1025,2.1736,10.6127,1.57079633,0,3.03591871,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",5.9731,-16.1223,7.0349,1.57079633,0,1.57603234,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_60.cgf",-2.186,-19.1145,6.571,1.57079633,0,0.00523542724,1,1,1},
{"objects/intermediates/elements/window_townhouse-j.cgf",-0.6355,2.0286,7.2344,1.57079491,-6.78499998e-08,3.04560141,0.84763,0.84763,1},
{"objects/intermediates/elements/window_townhouse-j.cgf",-2.5474,2.2126,7.2344,1.57079491,-6.78499998e-08,3.04560141,0.84763,0.84763,1},
})
addBuilding("troskovice_10_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/troskovice/troskovice_10_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-c-halfwhite.cgf",-1.8188,3.6776,1.2005,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-c-halfwhite.cgf",-3.6341,1.3861,1.2005,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-c-halfwhite.cgf",-3.6341,11.8198,1.2005,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-c-halfwhite.cgf",-2.3247,-1.1656,1.2005,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_c-thin-halfwhite.cgf",4.1086,7.1923,1.4266,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_c-thin-halfwhite.cgf",4.1086,12.1581,1.4266,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_c-thin-halfwhite.cgf",4.1086,1.3878,1.4266,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_c-thin-halfwhite.cgf",4.1086,4.9791,1.4266,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_c-darker.cgf",-1.102,-9.191,1.457,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_c-darker.cgf",1.2198,-9.191,1.457,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_c-darker.cgf",4.0908,-5.4012,1.457,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",-3.8821,7.8188,1.4022,1.57079733,9.93549663e-07,-1.55793724,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",-3.8821,-6.0584,1.4366,1.57079733,9.93549663e-07,-1.55793724,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",-3.8821,-3.6418,1.4022,1.57079733,9.93549663e-07,-1.55793724,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",2.0869,14.0088,1.4551,1.57079633,0,-3.1287317,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",-3.8821,5.0185,1.4022,1.57079733,9.93549663e-07,-1.55793724,1,1,1},
})
addBuilding("vinna_01_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/vinna/vinna_01_house.cgf",0,0,0.6824,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-k_60.cgf",7.0051,-12.5936,1.8864,1.57079633,0,1.66510332,1,1,1},
{"objects/intermediates/elements/window_townhouse-g_60_noglass.cgf",-1.3361,-25.4541,1.8676,1.57586252,0.00242819344,0.0926296423,0.75247,0.75247,0.75247},
{"objects/intermediates/elements/window_townhouse-g_60_noglass.cgf",5.5563,-24.838,1.8678,1.5457229,0.00522702178,0.0925155812,0.75247,0.75247,0.75247},
{"objects/intermediates/elements/doorway_townhouse-g_60.cgf",2.3717,0.1328,1.5368,1.53932571,-0.00131349077,-3.06580623,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_60.cgf",2.3774,-25.1026,1.4625,1.57079633,0,0.132730877,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",6.8734,-17.6206,2.2833,1.57079737,9.55939981e-07,-1.48451056,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",0.4676,-25.0846,9.7585,1.57079633,0,-3.05530737,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",4.1444,-24.7558,9.7585,1.57079633,0,-3.05530737,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_60.cgf",-1.3127,-25.8252,6.6052,1.57538266,8.71200763e-08,0.0863280376,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_60.cgf",2.3377,-25.5093,6.6052,1.57538266,8.71200763e-08,0.0863280376,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_60.cgf",7.5507,-16.3033,6.1392,1.57538333,-7.04860449e-07,1.66444482,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_60.cgf",8.0005,-21.0929,6.1392,1.57538333,-7.04860449e-07,1.66444482,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_60.cgf",5.8757,-25.2031,6.6052,1.57538266,8.71200763e-08,0.0863280376,1,1,1},
{"objects/intermediates/elements/doorway_wooden_b.cgf",6.5234,-5.5741,6.3433,1.55108252,-2.58702148e-07,1.65500132,1,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",6.7536,-7.6276,2.5817,1.58009931,2.56698112e-07,1.65848339,1,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",6.3254,-2.3091,6.7893,1.58009931,2.56698112e-07,1.65848339,1,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",6.749,-8.3379,6.8291,1.58009931,2.56698112e-07,1.65848339,1,1,1},
})
addBuilding("vinna_03_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/vinna/vinna_03_house.cgf",0,0,2.831,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-3.3402,-22.6606,6.6283,1.57079916,-1.64799842e-09,0.00116531148,0.87327,0.87327,0.87327},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",0.3102,-22.6606,6.6283,1.57079916,-1.64799842e-09,0.00116531148,0.87327,0.87327,0.87327},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",3.6396,-22.6606,6.6283,1.57079916,-1.64799842e-09,0.00116531148,0.87327,0.87327,0.87327},
{"objects/intermediates/elements/doorway_townhouse-c_60.cgf",0.25,-22.6555,1.1502,1.57079633,0,0.00189787613,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-c_60.cgf",-0.178,0.041,1.4424,1.57073268,1.17565904e-06,3.13409589,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-2.0547,0.0652,6.1992,1.57079633,0,3.13370698,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",1.9465,0.0342,6.2614,1.57072703,-2.61268188e-07,3.13405205,1,1,1},
{"objects/intermediates/elements/window_townhouse-h_60.cgf",-3.021,-22.655,1.6962,1.57286815,2.49049927e-07,-0.000240416142,1,1,1},
{"objects/intermediates/elements/window_townhouse-h_60.cgf",3.2812,-22.655,1.6962,1.57286815,2.49049927e-07,-0.000240416142,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-1.6584,-22.0759,10.4889,1.57080623,-5.83800261e-09,-3.1404132,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",2.0413,-22.0759,10.4889,1.57080623,-5.83800261e-09,-3.1404132,1,1,1},
})
addBuilding("vinna_05_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/vinna/vinna_05_house.cgf",0,0,0.6278,0,0,0,1,1,1},
{"objects/intermediates/elements/chimney_b.cgf",-4.1707,-14.9653,11.0416,-0.0523590085,-5.63799341e-07,1.46764747,1.49,1.49,1.49},
{"objects/intermediates/elements/doorway_townhouse-d_60.cgf",-2.1673,0.0941,1.5172,1.5707935,-7.27879172e-08,3.09011811,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_60.cgf",-5.2577,-24.5903,1.4563,1.57080198,4.28319408e-08,-0.0151435331,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",0.8652,-24.6831,6.4679,1.57079208,-3.21359997e-08,-0.0151492005,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",3.375,-0.1914,6.7727,1.57079915,7.27839225e-08,3.09012094,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-2.1664,0.094,6.7727,1.57079915,7.27839225e-08,3.09012094,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-3.0259,-24.0187,6.4385,1.57079208,-3.21359997e-08,3.12644345,1.16774,1.16774,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-5.7646,-23.9772,6.4385,1.57079208,-3.21359997e-08,3.12644345,1.16774,1.16774,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-4.3912,-23.998,8.0677,1.57079208,-3.21359997e-08,3.12644345,1.16774,1.16774,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",1.0943,-24.6865,2.1105,1.57079491,-1.07119999e-08,-0.0151492005,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-2.1709,-24.637,2.1105,1.57079491,-1.07119999e-08,-0.0151492005,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",3.0799,-0.1762,1.7932,1.5707935,-7.27799278e-08,3.09012377,1,1,1},
})
addBuilding("vinna_07_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/vinna/vinna_07_house.cgf",0,0,0.0376,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-k_60.cgf",3.3172,-23.4691,1.8148,1.57079633,0,1.44549037,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-6.6874,-29.6055,6.9208,1.57079633,0,-0.139390251,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",3.2519,-23.9076,6.9208,1.57079726,1.06401638e-06,1.43827836,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",2.5468,-0.4796,6.9208,1.57079633,0,3.00907438,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-1.779,-30.3588,6.9208,1.57079633,0,-0.158541,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",2.703,-28.0255,2.3382,1.57079726,1.06401638e-06,1.43827836,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-c_60.cgf",2.5746,-0.4622,1.1502,1.57079633,0,3.00907438,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-c_60.cgf",-1.7392,-30.3877,1.1966,1.57079633,0,-0.156586015,1,1,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-6.8398,-29.569,2.0941,1.57079633,0,-0.159128229,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-1.5032,0.0659,1.6078,1.57079633,0,3.00941172,1,1,1},
{"objects/intermediates/elements/niche_a.cgf",2.4519,-30.1523,6.9666,1.57079633,0,1.44549037,1,1,1},
{"objects/intermediates/elements/niche_a.cgf",1.524,-30.8585,6.9666,1.57079633,0,-0.125307813,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",0.2714,-0.1701,10.3948,1.57079633,0,3.00941172,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-3.6814,-30.0527,17.1488,3.14159265,1.57079633,3.14159265,1.13656,0.78851,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.4627,-30.5387,10.7214,1.5708049,-7.54687942e-07,-0.154610104,1.19569,1.125,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",3.3254,-23.5998,10.748,1.57080338,-5.52178641e-07,1.443341,1.19569,1.09805,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-3.2354,0.2648,10.748,1.57080347,-9.61027804e-07,3.0141381,1.19569,1.09805,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-6.8647,-29.6033,10.7079,1.57080479,6.11879864e-07,-0.144346767,1.19569,1.1597,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",3.7786,-0.634,10.748,1.57080347,-9.61027804e-07,3.0141381,1.19569,1.09805,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",2.8782,-26.9844,10.748,1.57080338,-5.52178641e-07,1.443341,1.19569,1.09805,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-3.2772,-31.1524,10.6412,1.57080391,7.31861471e-07,0.568519393,1.1478,1.58204,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-3.9173,-31.2721,10.6412,1.57080491,-5.47580064e-07,-0.202901451,1.1478,1.58204,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-3.1402,-30.5591,10.6412,1.57080339,-2.4198593e-07,-1.7861331,1.23269,1.58204,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-4.4661,-30.8964,10.6412,1.57080456,-4.7119378e-07,-0.966495415,1.1478,1.58204,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-4.6006,-30.2639,10.6412,1.57080339,-3.12050352e-07,-1.76630064,1.1478,1.58204,1},
})
addBuilding("vinna_08_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/vinna/vinna_08_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/chimney_c.cgf",1.1897,-13.0003,9.0815,0.00456672628,0.0521604721,-0.156960041,1.66,1.66,1.66},
{"objects/manmade/common_fixtures/doors/gate_b_doors.cgf",-6.724,-29.2254,0.6481,0,0,-0.122171946,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_a_doors.cgf",-7.1048,-10.2622,0.6208,0,0,-1.67551573,1.21,1.21,1.21},
{"objects/intermediates/elements/doorway_townhouse-k_60.cgf",-6.8294,-29.5423,2.3006,1.57079774,1.02240003e-07,-0.144715443,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-k_60.cgf",-7.3568,-10.2108,2.153,1.57079633,0,-1.70375625,1,1,1},
{"objects/intermediates/elements/doorway_blocks_a.cgf",-2.5607,0.2962,2.1547,1.57079633,0,2.97882365,1,1,1},
{"objects/intermediates/elements/window_townhouse-g_60.cgf",-1.9656,-30.2138,2.7764,1.60199477,-9.51288377e-07,-0.157856578,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-1.2728,-30.2152,7.2699,1.57079633,0,-0.136229043,1.06901,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-6.7743,-29.4852,7.2954,1.57079633,0,-0.136229043,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-8.1144,-16.9059,7.2985,1.57079726,1.06574306e-06,-1.70702659,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-9.3237,-26.1255,7.3077,1.57079726,1.06574306e-06,-1.70702659,1.07106,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",2.3472,-0.3885,2.6378,1.57079633,0,3.00155029,1,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-5.7201,-29.6944,10.9996,1.56978148,-1.19960162e-07,-0.134114302,1.51205,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",1.82,-0.4088,10.9994,1.56978289,-2.51499985e-08,-0.134114207,1.51205,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-8.1984,-16.5935,2.8411,1.58009966,9.48880293e-08,-1.71239013,1,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-8.9361,-22.0693,2.8411,1.58009966,9.48880293e-08,-1.71239013,1,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-1.3645,0.0302,10.9994,1.56978289,-2.51499985e-08,-0.134114207,1.51205,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-2.5344,-30.1242,10.9996,1.56978148,-1.19960162e-07,-0.134114302,1.51205,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-6.4504,-3.4281,2.245,1.58009966,9.48880293e-08,-1.71239013,1,1,1},
})
addBuilding("vinna_09_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/vinna/vinna_09_house.cgf",0,0,0.0323,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-f_100.cgf",6.0567,-1.1655,1.1393,1.5563942,3.29316043e-07,1.57056432,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",6.0419,1.5199,1.8213,1.55363111,1.13627113e-06,1.57197736,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",6.0337,2.4686,5.3221,1.56953233,-3.79200604e-09,1.57079033,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",6.0337,-1.7559,5.3221,1.56954633,-2.62499899e-08,1.57075433,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",2.9768,4.9805,5.4817,1.57079633,0,-3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",0.3307,-4.9952,5.7549,1.5298138,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",2.2324,4.9805,2.063,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-2.2583,4.9805,2.063,1.5655128,1.06173972e-06,-3.13637277,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-2.1852,4.9805,5.4817,1.57079633,0,3.13719727,1,1,1},
})
addBuilding("vinna_10_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/vinna/vinna_10_house.cgf",0,0,0.3679,0,0,0,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_v2.cgf",-16.3594,-6.7989,0.5157,0,0,-0.104719794,1.07,1.07,1.07},
{"objects/intermediates/elements/window_townhouse-e_shutters_closed.cgf",-11.8529,-7.9786,9.9137,1.57054699,-5.0878992e-07,-1.67920039,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-i_100.cgf",-16.4396,-7.1105,0.5637,1.57079633,0,-0.116435708,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",2.2502,9.9727,1.6587,1.57079633,0,0.172408121,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",5.3108,10.5056,1.6587,1.57079633,0,0.172408121,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",-4.3063,8.8309,1.6587,1.57079633,0,0.172408121,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",-7.5845,8.2601,1.6587,1.57079633,0,0.172408121,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",-1.0281,9.4018,1.6587,1.57079633,0,0.172408121,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_60.cgf",-5.2288,-3.9269,7.2234,1.57054844,-9.93051035e-07,3.01941908,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",-7.6244,-15.7226,10.374,1.55511132,5.23620546e-07,-0.131126324,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_60.cgf",-11.8529,-7.9787,9.9137,1.57054899,-4.00191981e-07,-1.67919839,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-f_60.cgf",5.7086,-5.4773,1.9403,1.57783358,6.93104269e-07,2.9909345,0.99999,0.99999,0.99999},
{"objects/intermediates/elements/doorway_townhouse-b_60.cgf",-11.1306,7.037,1.5729,1.57079633,0,0.577864283,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_60.cgf",10.1698,8.1788,1.4625,1.57079502,-5.41286512e-07,-0.78553617,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",0.8499,-16.886,6.5175,1.55598751,-6.08108137e-07,-0.124693378,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-12.2783,-11.8206,6.5539,1.57673033,-0.000948923414,-1.68056177,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",8.1165,-17.7968,6.5175,1.55598751,-6.08108137e-07,-0.124693378,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",13.0513,-18.4154,6.5175,1.55598751,-6.08108137e-07,-0.124693378,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",21.5281,-10.6614,7.4275,1.57672829,-0.000948237703,1.37516981,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",20.0553,-17.3154,7.4219,1.57672829,-0.000948237703,1.37516981,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",21.718,-14.2082,7.419,1.57672876,-0.000949128007,1.3503263,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",11.6835,-6.3702,3.02,1.57672778,-0.000948977168,2.98936901,0.99999,0.99999,0.99999},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-7.1046,-15.8598,6.7532,1.55666949,-0.00360384582,-0.13158357,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",-9.5993,-15.4989,14.3406,1.56363917,5.16565996e-07,-0.111356849,0.99999,0.99999,0.99999},
{"objects/intermediates/elements/window_stones_d.cgf",-11.7181,-6.7698,14.3406,1.56363924,-2.94187956e-07,-1.68215456,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",3.4881,-5.1141,7.3488,1.5827141,0.00287002676,2.99223893,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",-12.2811,-11.804,14.3406,1.56363924,-2.94187956e-07,-1.68215456,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",9.112,-5.9603,7.3651,1.5827141,0.00287002676,2.99223893,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",16.2869,-2.7996,2.6822,1.57079633,0,-1.20526678,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-16.0025,2.8419,2.4062,1.57079747,-8.36246116e-07,1.26537762,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-4.1408,-4.675,15.8954,1.56363826,2.11101951e-07,-0.128845576,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",14.6293,1.5312,2.6465,1.57079633,0,-1.20526678,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-5.4057,-4.5235,14.1734,1.56363826,2.11101951e-07,-0.128845576,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-17.0098,-0.3528,2.4855,1.57012058,-7.18466072e-07,1.26562144,1.00001,1.00001,1.00001},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-2.8351,-4.8563,14.1931,1.56363826,2.11101951e-07,-0.128845576,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-6.1021,13.9847,4.6694,1.56780947,-3.01375714e-07,-2.96733336,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-0.0281,15.0588,4.6377,1.56985512,1.69461905e-07,-2.96671455,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-15.3748,10.3634,4.6582,1.57079633,0,-2.57145195,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",6.7568,16.2618,4.6786,1.57080068,1.03769018e-06,-2.96642916,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",13.8815,11.9141,4.6981,1.57079764,5.30350003e-07,2.37276872,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",19.1432,4.0859,4.6808,1.56977444,-1.40580111e-07,1.93460455,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",21.951,-3.2766,4.6356,1.57079633,0,1.93503057,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-2.2355,-3.8725,20.3694,1.59282632,-7.36360337e-08,3.01491967,1.25,1.25,1.25},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.1647,-6.0795,20.3694,1.57379719,-0.00290322895,1.42793024,1.25,1.25,1.25},
{"objects/intermediates/elements/window_halftimber_a.cgf",-11.9048,-5.2275,20.3693,1.59282611,-5.89878547e-07,-1.6887449,1.25,1.25,1.25},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.9379,-11.4546,20.3694,1.57379598,-0.00290030772,1.42792918,1.25,1.25,1.25},
{"objects/intermediates/elements/window_halftimber_a.cgf",-6.8806,-16.2363,20.3693,1.56124709,-0.00455315174,-0.126295287,1.25,1.25,1.25},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.5443,-8.7189,20.3694,1.57379812,-0.00290215987,1.42792917,1.25,1.25,1.25},
{"objects/intermediates/elements/window_halftimber_a.cgf",-12.2195,-7.8834,20.3694,1.59282692,2.47400766e-06,-1.6887458,1.25,1.25,1.25},
{"objects/intermediates/elements/window_halftimber_a.cgf",-3.6225,-16.65,20.3843,1.56124709,-0.00455315174,-0.126295287,1.25,1.25,1.25},
{"objects/intermediates/elements/window_halftimber_a.cgf",-1.3187,-14.1017,20.3694,1.57379598,-0.00290030772,1.42792918,1.25,1.25,1.25},
{"objects/intermediates/elements/window_halftimber_a.cgf",-8.7504,-3.0428,20.3693,1.59282632,-7.36360337e-08,3.01491967,1.25,1.25,1.25},
{"objects/intermediates/elements/window_halftimber_a.cgf",-10.1299,-15.8238,20.3544,1.56124709,-0.00455315174,-0.126295287,1.25,1.25,1.25},
{"objects/intermediates/elements/window_halftimber_a.cgf",-5.523,-3.4538,20.3694,1.59282632,-7.36360337e-08,3.01491967,1.25,1.25,1.25},
{"objects/intermediates/elements/window_halftimber_a.cgf",-12.5448,-10.6281,20.3693,1.59282692,2.47400766e-06,-1.6887458,1.25,1.25,1.25},
{"objects/intermediates/elements/window_halftimber_a.cgf",-12.8586,-13.2761,20.3694,1.59282692,2.47400766e-06,-1.6887458,1.25,1.25,1.25},
})
addBuilding("vlasska_01_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/vlasska_01_house.cgf",0,0,8.7444,0,0,0,1,1,1},
{"objects/intermediates/elements/outhouse_castle_a_25.cgf",-3.1435,-12.9443,4.5592,1.57079633,0,0.000104651771,1.12406,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",-5.1981,-5.925,4.3052,0,-0,-1.57059409,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",-5.154,-2.9053,0.5377,0,-0,-1.57059409,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",1.3264,11.7368,0.863,0,0,-3.14139065,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",2.5393,-12.6519,-0.01,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-a_100.cgf",3.5615,12.0438,0.8632,1.54060757,-0.000791003792,-3.11856407,0.8601,0.8601,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",0.0128,12.8476,12.803,1.57079633,0,-3.14139184,1.28606,0.95276,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",-5.4947,7.4629,3.9081,1.57079733,9.9989899e-07,-1.57059333,1.1064,1.05587,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",-5.4947,1.5597,3.9081,1.57079733,9.9989899e-07,-1.57059333,1.1064,1.05587,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-5.487,-3.6123,1.4671,1.57079833,-2.02000028e-10,-1.57059433,1.00249,0.80119,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",0.6529,12.0063,2.0801,1.57079633,0,-3.14139184,1,1.12441,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",3.1661,-12.9455,1.154,1.57079633,1.41421311e-06,0.000202232476,1.00249,1.03048,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-5.487,-6.7771,5.6527,1.57079833,-2.02000028e-10,-1.57059433,0.93482,0.96168,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-5.4951,-10.0885,6.1712,1.57079633,0,-1.57062433,0.89093,1.01029,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-5.4951,6.9833,7.3041,1.57079633,0,-1.57062433,0.89093,1.01029,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-5.4951,2.569,7.3041,1.57079633,0,-1.57062433,0.89093,1.01029,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-4.0212,12.4765,7.298,1.57079633,0,-3.14142012,0.89093,0.94772,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",1.6148,12.8481,10.307,1.57079633,0,-3.14142012,0.89093,1.01029,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",3.1109,-12.9428,6.2871,1.57079633,0,0.000172534001,1.19174,1.22207,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-1.5848,12.8504,10.307,1.57079633,0,-3.14142012,0.89093,1.01029,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-5.4951,3.5017,7.3041,1.57079633,0,-1.57062433,0.89093,1.01029,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-1.4068,11.997,3.9133,1.57079633,0,-3.14142012,0.89093,1.15196,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-5.4951,-1.3821,7.3041,1.57079633,0,-1.57062433,0.89093,1.01029,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",1.3495,12.4765,7.298,1.57079633,0,-3.14142012,0.89093,0.94772,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-1.316,12.4765,7.298,1.57079633,0,-3.14142012,0.89093,0.94772,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-4.0055,11.997,3.9133,1.57079633,0,-3.14142012,0.89093,1.15196,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-5.4951,4.4243,7.3041,1.57079633,0,-1.57062433,0.89093,1.01029,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",4.0402,11.997,3.9133,1.57079633,0,-3.14142012,0.89093,1.15196,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",4.0556,12.4765,7.298,1.57079633,0,-3.14142012,0.89093,0.94772,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",2.2067,11.997,3.9133,1.57079633,0,-3.14142012,0.89093,1.15196,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-5.4944,-6.56,2.8166,1.57079833,-1.25999988e-10,-1.57067033,1,1,1},
})
addBuilding("vlasska_02_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/vlasska_02_house.cgf",0,0,7.332,0,0,0,1,1,1},
{"objects/manmade/common_fixtures/doors/barn_door_a_left.cgf",5.3974,-8.3542,-0.0459,0,0,1.55334329,1,1,1},
{"objects/manmade/common_fixtures/doors/barn_door_a_right.cgf",5.449,-5.3936,-0.0459,0,0,1.55334329,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",0.9883,10.321,0.8148,-0,0,-3.14159065,1.16048,1.12826,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",5.5647,-12.5251,1.8163,1.55164686,1.25079952e-07,1.59295179,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",0.0444,10.6242,2.0621,1.57079633,0,-3.14158983,1.16048,1.12826,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",0.6806,11.2392,12.1309,1.57079633,0,-3.14158983,1.26531,1.48116,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.5639,11.0755,9.0944,1.57079633,0,-3.14158983,1.26531,1.48116,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",3.1255,-4.2481,6.1225,1.57079633,0,5.6568525e-06,1.26531,1.48116,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",3.0454,10.6242,2.521,1.57079633,0,-3.14158983,1.17436,1.37903,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",4.4825,10.8325,6.1225,1.57079633,0,-3.14158983,1.26531,1.48116,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.5779,10.8325,6.1225,1.57079633,0,-3.14158983,1.26531,1.48116,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",0.6095,-4.6028,12.1309,1.57079633,0,5.6568525e-06,1.26531,1.48116,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-3.0799,10.8325,6.1225,1.57079633,0,-3.14158983,1.26531,1.48116,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-3.126,-4.2481,6.1225,1.57079633,0,5.6568525e-06,1.26531,1.48116,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",5.531,3.1541,2.521,1.57079633,0,1.57080033,1.17436,1.37903,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",0.6095,-4.4911,9.0944,1.57079633,0,5.6568525e-06,1.26531,1.48116,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.6208,-4.2481,6.1225,1.57079633,0,5.6568525e-06,1.26531,1.48116,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",5.531,6.263,2.521,1.57079633,0,1.57080033,1.17436,1.37903,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",0.6806,11.0755,9.0944,1.57079633,0,-3.14158983,1.26531,1.48116,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",5.5325,4.6851,6.1225,1.57079633,0,1.57080033,1.26531,1.48116,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",5.5325,-1.5677,6.1225,1.57079633,0,1.57080033,1.26531,1.48116,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.6349,-4.6028,12.1309,1.57079633,0,5.6568525e-06,1.26531,1.48116,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.6349,-4.4911,9.0944,1.57079633,0,5.6568525e-06,1.26531,1.48116,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",0.6236,-4.2481,6.1225,1.57079633,0,5.6568525e-06,1.26531,1.48116,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",5.5325,7.188,6.1225,1.57079633,0,1.57080033,1.26531,1.48116,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-2.9686,10.6242,2.521,1.57079633,0,-3.14158983,1.17436,1.37903,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",0.6665,10.8325,6.1225,1.57079633,0,-3.14158983,1.26531,1.48116,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",5.5325,0.9475,6.1225,1.57079633,0,1.57080033,1.26531,1.48116,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.5639,11.2392,12.1309,1.57079633,0,-3.14158983,1.26531,1.48116,1},
})
addBuilding("vlasska_03_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/vlasska_03_house.cgf",0,0,0.3828,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-k_100.cgf",2.8841,-13.9145,1.8789,1.57024306,-8.61604728e-07,-0.0695863069,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-k_100.cgf",1.7345,13.121,1.8428,1.57024336,5.72332597e-07,3.13343261,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-6.8961,10.198,6.4507,1.57058532,-3.35960333e-08,-1.58059337,0.81048,0.81048,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-6.946,3.6148,6.4507,1.57058532,-3.35960333e-08,-1.58059337,0.81048,0.81048,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",2.5111,13.0862,6.4774,1.57058561,1.00967593e-06,3.13775306,0.81048,0.81048,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-5.8103,-4.5413,7.2096,1.57058556,-5.56104559e-07,-1.40506263,0.81048,0.81048,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-0.7091,13.0986,6.4652,1.57058561,1.00967593e-06,3.13775306,0.81048,0.81048,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-3.8821,13.1108,6.4512,1.57058561,1.00967593e-06,3.13775306,0.81048,0.81048,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-0.9916,-13.3235,6.4469,1.57103836,-6.77631548e-07,-0.0762261545,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",2.1156,-13.5608,6.4469,1.57103836,-6.77631548e-07,-0.0762261545,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",0.5784,-13.4436,7.3586,1.57103836,-6.77631548e-07,-0.0762261545,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-5.2244,-8.0643,3.8412,1.57492839,1.06355178e-06,-1.3948993,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",-6.3476,-1.658,3.0422,1.58185791,-6.31673883e-07,-1.39525537,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_100.cgf",-6.9693,5.5187,3.0549,1.58031342,-2.94252161e-07,-1.57766942,1,1,1},
{"objects/intermediates/elements/window_stones_d.cgf",-3.3858,13.1578,2.004,1.57022498,7.41344073e-07,3.13428681,1,1,1},
{"objects/intermediates/elements/window_townhouse-p_100.cgf",-2.602,13.1015,10.5993,1.57030135,1.05558086e-07,3.1363049,1,1,1},
{"objects/intermediates/elements/window_townhouse-p_100.cgf",0.9538,13.0827,10.5993,1.57030135,1.05558086e-07,3.1363049,1,1,1},
})
addBuilding("vlasska_05_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/vlasska_05_house.cgf",0,0,3.6906,0,0,0,1,1,1},
{"objects/intermediates/elements/chimney_b.cgf",2.7021,7.0889,10.5319,-0.0761188667,-0.063378843,-1.75206073,1.16447,1.16447,1.16447},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",0.9199,-8.1902,-0.01,-0.00133025401,-7.78520034e-07,0.037922282,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",3.8019,10.3796,0.1288,-0.00133200186,-3.46988157e-07,3.13806865,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",-1.9153,-10.4321,2.8107,9.31702893e-07,-0.00133077553,1.56727069,1.44,1.44,1.44},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",-2.5555,10.6276,5.9577,1.56414102,8.16133884e-07,-3.13837247,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",0.9179,10.6388,5.9577,1.56414102,8.16133884e-07,-3.13837247,1,1,1},
{"objects/intermediates/elements/window_townhouse-k_60.cgf",3.515,10.6471,5.9577,1.56414102,8.16133884e-07,-3.13837247,1,1,1},
{"objects/intermediates/elements/window_townhouse-a_100.cgf",-2.2963,10.6759,1.6465,1.56873581,-6.5112769e-07,-3.13810661,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",1.5641,-8.4631,1.3668,1.56946531,-2.19288008e-07,0.0379230041,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",3.1241,10.6745,1.3668,1.56946555,4.83450037e-07,3.13806843,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-5.9358,5.017,3.3796,1.56054498,-2.33083928e-07,-1.55542897,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/wallpainting_vlasska_05.cgf",0,0,3.6906,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_60.cgf",0.796,-8.4287,5.7182,1.56160388,-0.00142654885,0.0302792872,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_60.cgf",-5.8854,6.8856,5.7182,1.53847136,9.41452609e-07,-1.55118546,1,1,1},
})
addBuilding("vlasska_06_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/vlasska_06_house.cgf",0,0,0.8495,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",1.1401,8.813,6.4357,1.57018114,-6.96000479e-08,3.14136638,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",5.2514,0.9124,6.4357,1.57018033,-8.40840035e-07,1.56806633,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-3.6191,8.813,6.4357,1.57018114,-6.96000479e-08,3.14136638,1,1,1},
{"objects/intermediates/elements/window_townhouse-c.cgf",5.5841,9.1424,6.539,1.57505603,-8.94398711e-08,2.36533242,0.85855,0.85855,0.80985},
{"objects/intermediates/elements/window_roof_a.cgf",2.5034,5.3572,13.1214,-0.952268782,1.91132007e-07,-1.54763285,1.10021,0.79288,0.79288},
{"objects/intermediates/elements/window_roof_a.cgf",2.7726,-6.5545,13.4288,-0.991200882,-0.0130344206,-1.52681484,1.11976,0.77816,0.77816},
{"objects/intermediates/elements/window_roof_a.cgf",2.7168,-0.5971,13.0653,-0.983896182,1.90136168e-07,-1.5476336,1.16603,0.83113,0.83113},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",-2.3353,8.5642,0.8323,-6.19999992e-05,6.81999991e-09,-3.14137265,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors_wing_left.cgf",4.9362,-0.6526,-0.01,-6.82000535e-09,-6.22254207e-05,1.57101553,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",1.8711,8.8175,2.4066,1.56898472,-1.51157995e-07,3.14142578,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",5.2493,-5.3592,5.9321,1.56898533,-1.34591971e-07,1.56954333,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",5.2616,0.0355,1.1734,1.57133233,4.18079967e-08,1.57064033,1,1,1.49413},
{"objects/intermediates/elements/window_townhouse-m_100.cgf",1.6055,-9.6523,7.6751,1.56972687,-1.31259862e-08,0.113759816,0.77151,0.77151,1},
{"objects/intermediates/elements/window_townhouse-m_100.cgf",0.2375,-9.8104,5.9708,1.56972687,-1.31259862e-08,0.113759816,0.77151,0.77151,1},
{"objects/intermediates/elements/window_townhouse-m_100.cgf",3.0833,-9.4853,5.9708,1.56972687,-1.31259862e-08,0.113759816,0.77151,0.77151,1},
{"objects/intermediates/elements/doorway_townhouse-b_150.cgf",-3.0495,8.817,2.3122,1.5707341,6.77599572e-09,-3.14137486,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",5.511,7.4407,6.6306,1.57079687,1.30411978e-06,0.794377951,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_150.cgf",5.2577,4.7211,3.0951,1.57014133,8.17340134e-08,1.57409933,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",3.9971,9.0617,6.6306,1.57079633,0,-2.34721601,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.3365,8.7942,10.7168,1.57079633,0,3.14159265,0.71834,1.02332,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-1.1895,8.7943,10.7217,1.57079633,0,3.14159265,0.71834,1.02332,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.7404,8.7943,13.9766,1.57079633,0,3.14159265,0.71834,1.02592,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/wallpainting_vlasska_06.cgf",0,0,0.8495,0,0,0,1,1,1},
})
addBuilding("vlasska_07_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/vlasska_07_house.cgf",0,0,0.2405,0,0,0,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_a_doors.cgf",10.079,2.6465,0.0427,-0.00787009453,6.39752006e-07,1.43968727,1.3334,1.3334,1.3334},
{"objects/intermediates/elements/doorway_townhouse-k_100.cgf",10.4098,2.6168,1.9634,1.56292644,-5.40479804e-07,1.43968645,1,1,1},
{"objects/intermediates/elements/window_townhouse-h_100.cgf",-7.9738,-5.0711,7.0097,1.56237759,3.90286133e-05,0.0610161835,0.6927,0.6927,1},
{"objects/intermediates/elements/window_townhouse-h_100.cgf",9.7366,-2.3837,3.4181,1.5630185,4.35161845e-07,1.43554827,0.6927,0.6927,1},
{"objects/intermediates/elements/window_townhouse-h_100.cgf",-8.549,-5.0724,7.0097,1.56237759,3.90286133e-05,0.0610161835,0.6927,0.6927,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",9.8085,-1.1814,10.0899,1.57079739,-9.31715385e-07,1.43850492,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-12.1936,-1.9286,7.1986,1.57079732,1.00353844e-06,-1.57788534,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",9.9898,0.1808,13.3955,1.57079739,-9.31715385e-07,1.43850492,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",10.1667,1.5103,10.0899,1.57079739,-9.31715385e-07,1.43850492,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",9.6584,-2.6429,6.2295,1.56093883,-3.72259778e-07,1.43569501,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",7.0031,-5.061,6.2181,1.5609378,1.22029841e-06,0.00254278198,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",2.8303,-5.0621,6.218,1.5609378,1.22029841e-06,0.00254278198,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",10.0218,0.0303,6.2295,1.56093883,-3.72259778e-07,1.43569501,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",10.384,2.6946,6.2295,1.56093883,-3.72259778e-07,1.43569501,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-5.9067,-5.1022,3.2633,1.57006518,-4.21872139e-07,-0.00115399844,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",3.1427,-5.094,3.2632,1.57006518,-4.21872139e-07,-0.00115399844,1,1,1},
})
addBuilding("vlasska_08_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/vlasska_08_house.cgf",0,0,1.8146,0,0,0,1,1,1},
{"objects/intermediates/elements/window_roof_a.cgf",7.8553,0.8161,15.3354,-1.04012986,0.0160482449,-1.62392545,1,0.72154,0.46891},
{"objects/intermediates/elements/window_roof_a.cgf",4.3245,5.7885,15.345,-1.15837269,0.0285741955,-0.0235064456,1,0.72154,0.46891},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",-6.0479,7.5176,1.8527,1.55643326,3.86121969e-07,3.07211779,1,1,1},
{"objects/intermediates/elements/window_townhouse-h_100.cgf",9.564,0.9514,0.5338,1.52369082,7.53429836e-07,1.48324408,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100.cgf",-2.5201,7.2692,1.1429,1.55273307,-4.88995894e-07,3.06447881,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",2.3301,6.9401,2.2571,1.53648604,9.27716032e-07,3.08764146,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",5.9044,6.7454,2.3061,1.53648604,9.27716032e-07,3.08764146,1,1,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",5.2481,6.6751,8.0798,1.57079774,5.15379384e-08,3.06869082,1.22943,1.25501,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-11.2245,3.3432,5.2623,1.57079833,1.58399885e-08,-1.58663649,1.49403,1.50307,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",2.0737,7.3027,11.0835,1.57079774,5.15379384e-08,3.06869082,1.22943,1.25501,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",9.4587,2.1026,8.0845,1.57079737,-9.5734228e-07,1.48720298,1.23725,1.2409,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-5.7184,7.451,5.2638,1.57079774,5.15379384e-08,3.06869082,1.24222,1.15885,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-5.7174,7.4456,9.3958,1.57079774,5.15379384e-08,3.06869082,1.23725,1.2409,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",2.9058,7.2433,11.0917,1.57079774,5.15379384e-08,3.06869082,1.23725,1.2409,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",2.3774,-6.653,8.1248,1.57079774,2.42600165e-09,-0.00343088495,1.23725,1.2409,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-11.2385,2.4582,5.2623,1.57079833,1.58399885e-08,-1.58663649,1.52229,1.50307,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-6.7519,-6.6654,5.3879,1.57079774,2.42600165e-09,-0.00343088495,1.23725,1.2409,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-5.9469,-6.6682,5.3879,1.57079774,2.42600165e-09,-0.00343088495,1.23725,1.2409,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-6.7336,-6.6655,9.4609,1.57079774,2.42600165e-09,-0.00343088495,1.23725,1.2409,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",9.6422,-1.0167,11.0917,1.57079729,1.03311982e-06,1.50340858,1.23725,1.2409,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",9.2853,-0.2392,8.0845,1.57079833,6.78739968e-08,1.50290929,1.23725,1.2409,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",9.2307,-1.0424,8.0845,1.57079833,6.78739968e-08,1.50290929,1.23725,1.2409,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",7.9949,-5.8449,11.1693,1.57079765,-4.9666016e-07,0.717687165,1.38681,1.2409,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",9.5141,2.9057,8.0845,1.57079833,6.46339574e-08,1.50615109,1.23725,1.2409,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-6.5495,7.505,9.3876,1.57079774,5.15379384e-08,3.06869082,1.22943,1.25501,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-9.0287,7.6836,5.2638,1.57079774,5.15379384e-08,3.06869082,1.09379,1.15885,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",6.1339,7.0048,11.0917,1.57079774,5.15379384e-08,3.06869082,1.23725,1.2409,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-5.9286,-6.6682,9.4609,1.57079774,2.42600165e-09,-0.00343088495,1.23725,1.2409,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",6.0611,6.617,8.0881,1.57079774,5.15379384e-08,3.06869082,1.23725,1.2409,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",9.8512,2.1297,11.0917,1.57079737,-9.5734228e-07,1.48720298,1.23725,1.2409,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",2.086,6.8987,8.0798,1.57079774,5.15379384e-08,3.06869082,1.22943,1.25501,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",7.7598,-5.5306,8.1248,1.57079682,1.32610211e-06,0.709716472,1.42209,1.2409,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",9.6964,-0.2135,11.0917,1.57079729,1.03311982e-06,1.50340858,1.23725,1.2409,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",2.7866,-7.0425,11.0947,1.57079774,-4.02400477e-09,0.00569080642,1.23725,1.2409,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",2.9181,6.8393,8.0881,1.57079774,5.15379384e-08,3.06869082,1.23725,1.2409,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",5.3019,7.0643,11.0835,1.57079774,5.15379384e-08,3.06869082,1.22943,1.25501,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",1.9816,-7.0398,11.0947,1.57079774,2.42600165e-09,-0.00343088495,1.23725,1.2409,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",9.9184,2.9319,11.0917,1.57079833,6.45200658e-08,1.5062651,1.23725,1.2409,1},
})
addBuilding("vlasska_10_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/vlasska_10_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/window_roof_a.cgf",0.1077,-11.8423,13.2379,-0.909335968,-3.74432342e-07,-2.89630032,1,0.61792,0.46742},
{"objects/intermediates/elements/window_roof_a.cgf",7.2059,-10.0554,13.2304,-0.901589647,0.00476547907,-2.90242391,1,0.61792,0.46742},
{"objects/intermediates/elements/window_roof_a.cgf",4.3326,-12.8201,10.7656,-0.891585384,0.00697374928,-2.90493889,1,0.61792,0.46742},
{"objects/intermediates/elements/window_roof_a.cgf",-2.6937,-14.4567,10.6728,-0.909479952,0.0150183974,-2.91559681,1,0.61792,0.46742},
{"objects/intermediates/elements/window_roof_a.cgf",11.5024,-10.9433,10.7034,-0.887200188,-6.75811884e-07,-2.89630232,1,0.61792,0.46742},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-8.0044,3.7583,7.6212,1.57230056,9.2875991e-08,0.269576986,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-16.3951,4.7696,7.7524,1.57013038,2.18531899e-07,-1.32627264,0.89728,0.9453,1.43339},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-13.5639,9.9079,7.78,1.59316064,-8.9998786e-07,-2.82258814,1,1,1},
{"objects/intermediates/elements/window_townhouse-f_100.cgf",-11.6177,2.6242,7.7307,1.57013045,-2.50719769e-07,0.340717371,1,1,1},
{"objects/intermediates/elements/window_townhouse-g_100_noglass.cgf",-6.7363,9.46,8.1871,1.57695412,9.66459611e-08,1.87431036,0.86972,0.86972,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",-4.0202,11.7597,1.913,1.55974843,7.03299983e-07,3.14146395,1.18489,1.18489,0.76593},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",14.1603,-11.9271,2.1848,1.52855121,3.40410056e-07,0.304103183,1,1,1},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",9.0296,-13.3621,2.2104,1.47752646,0.0178441873,0.275827066,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-4.142,-16.5881,-3.0374,1.56744737,1.51140134e-08,0.175058749,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",3.6948,12.6597,2.8846,1.51579478,-3.99082167e-07,-2.96352355,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",17.3227,-3.8237,1.6632,1.47170568,7.67295794e-07,1.81545951,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",9.3,-13.5043,-2.1469,1.56984728,-5.84855869e-07,0.32808493,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",10.5597,11.6237,2.8796,1.52137943,-2.25260131e-07,2.11827951,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-4.0856,-16.3774,1.8036,1.50378729,1.05398883e-06,0.194453807,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",13.0535,6.8327,2.9116,1.54008274,-1.56821961e-07,2.04224841,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-11.6827,-10.7804,1.7392,1.47701941,1.23696805e-06,-1.28661379,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",1.6927,-15.1367,1.7679,1.43848222,5.18336243e-07,0.165515722,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",15.7478,1.3326,2.8971,1.51935528,-1.41336137e-07,2.04521564,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-10.812,-14.5275,1.7524,1.47172152,-4.42695967e-07,-1.33624798,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-10.8296,2.4268,12.4769,1.57079493,2.16050032e-07,0.306742014,0.84975,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-10.8541,10.8806,12.4769,1.57079493,2.19609736e-07,0.311837211,0.84975,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-15.6871,5.2092,12.4769,1.57079545,1.11284205e-06,-1.33006043,0.84975,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-5.556,6.1482,12.4769,1.57079435,3.04311693e-07,-1.26529787,0.84975,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-12.825,1.7928,12.4769,1.57079471,-1.17508528e-06,0.314759763,0.84975,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-6.5904,3.7594,12.4769,1.57079493,2.16050032e-07,0.306742014,0.84975,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-15.1839,3.1412,12.4769,1.57079545,1.11284205e-06,-1.33006043,0.84975,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-6.8773,10.3502,12.4769,1.57079435,3.04311693e-07,-1.26529787,0.84975,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-14.876,9.6096,12.4769,1.57079493,2.19609736e-07,0.311837211,0.84975,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-12.9415,10.2213,12.4769,1.57079493,2.14009981e-07,0.303823043,0.84975,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-8.6397,3.1135,12.4769,1.57079471,-1.17508528e-06,0.314759763,0.84975,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-16.2154,7.3605,12.4769,1.57079545,1.11284205e-06,-1.33006043,0.84975,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-6.214,8.2511,12.4769,1.57079435,3.04311693e-07,-1.26529787,0.84975,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-8.9277,11.4864,12.4769,1.57079493,2.14009981e-07,0.303823043,0.84975,1,1},
})
addBuilding("vlasska_11_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/vlasska_11_house_part2.cgf",0,0,5.7415,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/vlasska_11_house_int_a.cgf",-34.4336,-9.6375,5.7415,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/vlasska_11_house_part4.cgf",-34.7521,-8.541,5.7415,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/vlasska_11_house_int_b.cgf",-2.7176,3.6255,5.7415,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/vlasska_11_house.cgf",-15.308,6.269,5.7415,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/vlasska_11_house_part3.cgf",-13.4196,-13.9469,5.7415,0,0,0,1,1,1},
{"objects/manmade/common_fixtures/fireplaces/fireplace_castle_b.cgf",-36.9451,2.017,9.8965,0,0,1.89629986,1,1,1},
{"objects/intermediates/elements/oriel_kh_a.cgf",-29.63,-19.8881,9.3518,1.56937337,-1.42860078e-07,0.158983649,1,1,0.83248},
{"objects/intermediates/elements/fireplace_fancy_b_250.cgf",-32.5578,-15.1118,10.8213,1.57078809,-4.75058001e-07,0.965556684,1.07525,1.17973,1.07525},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/vlasska_11_house_int_c.cgf",-15.308,6.269,5.7415,0,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-34.8685,-20.7738,11.5689,1.56964572,2.83216001e-07,0.160446307,1,1,0.64477},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-40.7008,-7.3338,11.6373,1.55470627,1.73548071e-07,-1.3676898,1,1,0.76795},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-38.5083,-18.1545,11.6183,1.56866825,-0.000555495098,-1.37871754,0.99999,0.99999,0.65261},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-39.7321,-12.2649,11.5331,1.55470676,6.0457994e-07,-1.36700529,1,1,0.77847},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-41.7611,-2.4311,11.6362,1.55470541,-2.65299622e-07,-1.37287719,1,1,0.82651},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-29.475,-5.2728,11.5979,1.5547058,-6.89807839e-07,1.82546416,1,1,0.66572},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-26.769,-15.9463,11.6299,1.56514888,-0.00056866519,1.81200923,0.99999,0.99999,0.58365},
{"objects/intermediates/elements/window_townhouse-c_150.cgf",-28.1772,-10.0935,11.5968,1.55470568,8.6987065e-07,1.84735082,1,1,0.74311},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/vlasska_11_house_wallpaintings.cgf",-15.33322,6.25673,5.7415,0,0,0,0.998636,0.999169,1},
{"objects/intermediates/elements/toilet_castle_smallwindow.cgf",-39.6398,-13.24,4.5154,1.5678653,7.65124464e-07,-1.39673845,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-i_100.cgf",-3.9645,-5.2176,4.9945,1.56658049,6.23598082e-07,-1.09250942,1,1,1.0839},
{"objects/intermediates/elements/doorway_townhouse-i_100.cgf",-16.8612,9.5693,6.0105,1.56657559,1.24919994e-06,-2.83218659,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-e_100_half-red.cgf",-5.4487,6.426,6.1127,1.56992659,0.000682723347,0.479258212,1,1,1.00614},
{"objects/intermediates/elements/doorway_townhouse-e_100_half-red.cgf",-0.868,-11.9898,1.127,1.56992804,0.00068186781,-1.09292759,1,1,1.47405},
{"objects/intermediates/elements/doorway_townhouse-e_100_half-red.cgf",-26.4269,-15.8226,2.5812,1.56992719,0.00068315084,1.81543172,1,1,1.3617},
{"objects/intermediates/elements/doorway_townhouse-e_100_half-red.cgf",-26.427,-15.8226,2.5812,1.56993116,0.000682662788,1.81543172,1,1,1.3617},
{"objects/intermediates/elements/doorway_townhouse-g_100.cgf",-30.8935,0.2732,11.3485,1.54881373,1.44762006e-07,1.84158219,1,1,1},
{"objects/natural/vegetation/bushes/vitis/vitis_house_trunk_d_corner.cgf",-9.4821,3.9247,5.9567,0.0831698716,0.0263070041,2.06138106,1.45,1.45,1.45},
{"objects/intermediates/elements/doorway_townhouse-f_100.cgf",-33.3455,-8.953,6.0406,1.57089184,-0.0206713274,-2.95540372,1,1,0.96802},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",-28.8939,-20.0401,6.2334,1.56348109,2.74673887e-07,0.15566505,1,1.12548,1.20266},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",-34.8402,-21.0363,6.3253,1.57423902,-1.03356704e-06,0.156034582,1,1.12549,1.20267},
{"objects/intermediates/elements/window_townhouse-e_100.cgf",-38.8013,-18.1357,6.3332,1.57423831,-1.24340553e-06,-1.35992457,1,1.12548,1.20266},
{"objects/intermediates/elements/doorway_townhouse-f_60.cgf",-35.3725,-14.3998,6.0356,1.56294314,2.95691987e-07,-2.95540424,1,1,1.39356},
{"objects/intermediates/elements/doorway_townhouse-f_60.cgf",-33.3274,-17.1638,6.0168,1.57302736,-0.00430133413,-1.37980537,1,1,1.17138},
{"objects/intermediates/elements/window_townhouse-h_100.cgf",-27.861,-11.0104,8.2886,1.56313855,-5.10343848e-07,1.79180443,1,1,1.16424},
{"objects/intermediates/elements/doorway_townhouse-c_60.cgf",-21.1312,6.097,11.2491,1.5708917,-0.0206715181,-1.2415183,1.00001,1.00001,1.22333},
{"objects/intermediates/elements/doorway_townhouse-c_60.cgf",-35.2997,-14.395,11.0526,1.5674832,-1.20877518e-06,-2.95080015,1,1,1.39931},
{"objects/intermediates/elements/doorway_townhouse-c_60.cgf",-33.3314,-17.2124,11.05,1.56748521,-6.12239774e-07,-1.38000284,1,1,1.19116},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-30.5495,-0.1122,15.8807,1.57115193,-1.61620606e-06,1.82231781,0.72649,0.72649,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-29.3149,-4.9167,15.8807,1.57115193,-1.61620606e-06,1.82231781,0.72649,0.72649,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-40.7103,-7.6516,15.8813,1.57115086,-9.93560995e-07,-1.3787645,0.72649,0.72649,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-35.239,3.625,15.8519,1.57115042,8.67894523e-07,-2.81751061,0.72648,0.72648,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-31.8101,-20.3213,15.882,1.57114949,2.87520181e-07,0.150687023,0.72648,0.72648,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-38.7972,-17.3149,15.8813,1.57115086,-9.93560995e-07,-1.3787645,0.72649,0.72649,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-39.678,-12.8745,15.8813,1.57115086,-1.70814885e-06,-1.37473339,0.72649,0.72649,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-34.3807,-20.7192,15.882,1.57114949,2.87520181e-07,0.150687023,0.72648,0.72648,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-27.9578,-10.1979,15.8807,1.57115193,-1.61620606e-06,1.82231781,0.72649,0.72649,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-29.2361,-19.9181,15.882,1.57114949,2.87520181e-07,0.150687023,0.72648,0.72648,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-39.0331,2.364,15.8519,1.57115042,8.67894523e-07,-2.81751061,0.72648,0.72648,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-41.6823,-2.8047,15.8812,1.57115086,-9.93560995e-07,-1.3787645,0.72649,0.72649,1},
{"objects/intermediates/elements/window_halftimber_glass_a.cgf",-26.9187,-14.3035,15.8807,1.57115193,-1.61620606e-06,1.82231781,0.72649,0.72649,1},
{"objects/intermediates/elements/doorway_townhouse-b_100.cgf",-29.0044,-6.6783,7.4708,1.56878522,1.21597988e-06,1.81726178,1,1,1.13169},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",9.1442,-3.3449,7.2694,1.57112119,8.95597826e-07,2.10750592,1,1,1.26331},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",4.9956,-13.1356,7.238,1.57159519,6.27005549e-07,0.473789297,1,1,1.17986},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-1.0433,-11.0738,7.0337,1.57079633,0,-1.09112887,1,1,1.19674},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",9.2636,-11.1639,3.0162,1.57111773,-4.88793713e-07,0.473789297,1,1,1.37564},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",8.859,-11.1217,7.2673,1.57111773,-4.88793713e-07,0.473789297,1,1,1.19437},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-7.0826,0.5585,7.3383,1.57079633,0,-1.09113129,1,1,1.19051},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",4.4592,-13.6736,2.8875,1.5698407,8.49071612e-07,0.473787922,1,1,1.40111},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-17.7085,9.1945,21.7135,1.58682426,5.23957566e-07,-2.81336248,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-12.2383,3.4911,18.4481,1.5732132,5.91060267e-07,0.313262204,1,1,0.60542},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-16.3292,2.0806,18.4486,1.58682345,2.67396188e-07,0.313262134,1,1,0.69034},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-15.12,10.0275,13.5222,1.57321107,3.73320239e-07,-2.82431374,1,1,0.96329},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-18.085,9.0486,13.5217,1.5868237,5.90782737e-07,-2.84801398,1,1,0.87595},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-25.3028,6.7152,11.2108,1.58682426,5.23957566e-07,-2.81336248,1,1,0.76025},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-28.9751,5.4646,11.2108,1.58682426,5.23957566e-07,-2.81336248,1,1,0.77656},
{"objects/intermediates/elements/window_townhouse-i_150.cgf",-40.7114,-8.9191,6.7818,1.57413405,-0.0031763572,-1.37725417,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_150.cgf",-41.3903,-5.6803,6.7755,1.55211694,-0.0011142528,-1.39053107,1,1,1},
{"objects/natural/vegetation/vines/vine_cluster_b.cgf",-23.0584,-17.5015,-1.895,0.0871477713,-0.00456076343,0.191788263,1,1,1},
{"objects/natural/vegetation/vines/vine_cluster_b.cgf",-23.3191,-17.8441,1.2085,0.125814394,0.86976643,0.222569252,1,1,1},
{"objects/natural/vegetation/vines/vine_cluster_b.cgf",-25.1023,-17.9805,-0.2656,0.0698121666,-8.64584651e-07,0.1396264,1,1,1},
{"objects/natural/vegetation/vines/vine_cluster_b.cgf",-26.3111,-13.9234,6.9556,3.06899195,0.00532570385,0.218565058,1,1,1},
{"objects/natural/vegetation/vines/vine_cluster_b.cgf",-8.9547,4.537,5.7192,-0.00152910644,0.104786752,-2.81015397,0.76,1,1},
{"objects/natural/vegetation/vines/vine_cluster_b.cgf",-25.8341,-19.3702,4.8185,-6.94692834e-07,0.0872656758,-2.96705942,0.603,1,1},
{"objects/natural/vegetation/vines/vine_cluster_b.cgf",-27.5346,-19.4891,10.6696,-3.14159211,-0.0698138209,0.174533577,0.9,1,1},
{"objects/natural/vegetation/vines/vine_cluster_b.cgf",-27.8804,-19.6661,13.8275,-3.84204609e-08,-0.104719063,-3.01941937,0.69687,0.7743,0.7743},
{"objects/natural/vegetation/vines/vine_cluster_b.cgf",-26.7677,-19.3546,6.278,0,-0,-2.96705927,0.9,1,1},
{"objects/natural/vegetation/vines/vine_cluster_a.cgf",-9.2122,4.3159,5.7245,0.016503473,-0.00568178788,2.14670947,0.76,1,1},
{"objects/natural/vegetation/vines/vine_cluster_a.cgf",-8.9412,4.4409,5.7194,0.0173231477,-0.00212606548,1.93729838,0.76,1,1},
{"objects/natural/vegetation/vines/vine_cluster_a.cgf",-24.3456,-18.2513,5.079,3.07177835,-9.89900672e-07,-3.00196619,1,1,1},
{"objects/natural/vegetation/vines/vine_cluster_a.cgf",-25.5441,-14.0176,0.4654,0.0523607296,-5.83092057e-07,-2.93215243,0.76,1,1},
{"objects/natural/vegetation/vines/vine_cluster_a.cgf",-24.3861,-13.9095,-0.6722,0.0607380478,1.37844095e-07,-2.9321536,0.76,1,1},
{"objects/natural/vegetation/vines/vine_cluster_a.cgf",-27.1842,-19.428,10.5279,0,-0,-2.96705927,0.9,1,1},
{"objects/natural/vegetation/vines/vine_cluster_a.cgf",-26.0264,-17.8904,1.3724,0,0,-1.32645076,1,1,1},
{"objects/natural/vegetation/vines/vine_cluster_a.cgf",-30.018,-19.9549,13.5367,0,-0,-2.94960591,0.67338,0.7482,0.7482},
{"objects/natural/vegetation/vines/vine_cluster_a.cgf",-26.2376,-17.126,4.9432,-0.0174544165,1.58773942e-07,-1.32644987,0.76,1,1},
{"objects/natural/vegetation/vines/vine_cluster_a.cgf",-26.2366,-17.1255,6.2356,0.0523601579,5.37288094e-07,-1.32644908,0.76,1,1},
{"objects/natural/vegetation/vines/vine_cluster_a.cgf",-26.0264,-17.8904,2.6009,0,0,-1.32645076,1,1,1},
{"objects/natural/vegetation/bushes/vitis/vitis_house_a_branches.cgf",-18.6947,-16.8394,1.255,0.104751549,0.00182566875,0.157031832,1.4625,1.4625,1.4625},
{"objects/natural/vegetation/bushes/vitis/vitis_house_a_branches.cgf",-23.5692,-17.3924,1.2867,0.104751549,0.00182566875,0.157031832,1.4625,1.4625,1.4625},
{"objects/natural/vegetation/bushes/vitis/vitis_house_a_branches.cgf",-24.7285,-13.7737,1.232,-0.0157857019,-0.013613814,0.160106682,1.97,1.97,1.97},
{"objects/natural/vegetation/bushes/vitis/vitis_house_a_branches.cgf",-9.8007,4.2272,6.1009,0.0341795221,-0.0127432224,0.295899909,1,1,1},
{"objects/natural/vegetation/bushes/vitis/vitis_house_a_branches.cgf",-10.7052,4.2214,12.0557,0.0369680206,-0.307958955,0.349972866,1.3002,1.3002,1.3002},
{"objects/natural/vegetation/bushes/vitis/vitis_house_a_branches.cgf",-26.6134,-16.1502,7.0151,-0.00508692102,0.0486295098,1.84515671,1.4625,1.4625,1.4625},
{"objects/natural/vegetation/bushes/vitis/vitis_house_a_branches.cgf",-26.8644,-14.8716,4.353,-0.00762559622,0.048297626,1.79273643,1.4625,1.4625,1.4625},
{"objects/natural/vegetation/vines/vine_mid_e.cgf",-26.3217,-16.4691,1.3545,0,0,-1.30899667,1,1,1},
{"objects/natural/vegetation/vines/vine_mid_b.cgf",-22.4577,-17.7913,1.8189,0.11230203,-0.763777047,0.0483676361,1,1,1},
{"objects/natural/vegetation/vines/vine_mid_b.cgf",-10.6857,4.1777,11.8386,-0.00227490959,0.837823367,-2.81168378,0.76,1,1},
{"objects/natural/vegetation/vines/vine_mid_b.cgf",-9.3463,4.4699,8.6188,-0.0015208013,-0.0173876965,-2.80996552,0.76,1,1},
{"objects/natural/vegetation/vines/vine_mid_b.cgf",-9.9911,4.2292,9.5337,-0.0403859208,0.504739136,-2.8906161,0.76,1,1},
{"objects/natural/vegetation/vines/vine_mid_b.cgf",-9.2899,4.4843,11.9411,-0.0015208013,-0.0173876965,-2.80996552,0.76,1,1},
{"objects/natural/vegetation/vines/vine_mid_b.cgf",-25.8903,-19.1314,8.0658,3.05852973,0.0351185105,1.70597995,0.7482,1,1},
{"objects/natural/vegetation/vines/vine_mid_b.cgf",-25.9562,-19.0694,9.2385,3.09347555,-0.0170605163,1.71032212,0.7482,1,1},
{"objects/natural/vegetation/vines/vine_mid_c.cgf",-24.1666,-17.8047,1.1856,0.215567446,0.0549539259,0.165882458,0.8,0.8,0.8},
{"objects/natural/vegetation/vines/vine_mid_c.cgf",-21.5811,-17.5933,1.1856,0.215567446,0.0549539259,0.165882458,0.8,0.8,0.8},
{"objects/natural/vegetation/vines/vine_mid_c.cgf",-22.9489,-17.7198,1.1856,0.215567446,0.0549539259,0.165882458,0.8,0.8,0.8},
{"objects/natural/vegetation/vines/vine_mid_c.cgf",-26.251,-16.8904,1.3765,0.244346643,2.71619918e-07,-1.23918485,1,1,1},
{"objects/natural/vegetation/vines/vine_mid_c.cgf",-20.6681,-17.6258,1.1856,0.211307634,0.0697475064,0.0975203305,0.8,0.8,0.8},
{"objects/natural/vegetation/vines/vine_mid_c.cgf",-27.0895,-13.9256,1.4194,0.244346643,2.71619918e-07,-1.23918485,1,1,1},
{"objects/natural/vegetation/vines/vine_mid_c.cgf",-25.4696,-18.2166,1.2904,0.133448577,-0.0131213951,0.144589974,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-15.5738,10.0712,26.5071,1.57131782,1.46009912e-07,0.320820814,0.99266,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-18.656,9.0488,26.5071,1.57131782,1.46009912e-07,0.320820814,0.89306,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-14.0809,2.4621,26.5216,0,1.57079633,0,1.42778,1,1},
{"objects/natural/vegetation/vines/vine_small_b.cgf",-8.8546,3.7104,5.923,0.0751611176,0.0321843387,2.06131674,0.76,1,1},
{"objects/natural/vegetation/vines/vine_small_b.cgf",-25.8312,-18.959,8.1354,0.0523600087,-1.10870839e-06,-1.34390303,0.9,1,1},
{"objects/natural/vegetation/vines/vine_small_b.cgf",-25.815,-18.8487,6.9604,0.0523600087,-1.10870839e-06,-1.34390303,0.9,1,1},
{"objects/natural/vegetation/vines/vine_small_b.cgf",-26.1088,-17.64,4.5244,0,-0,-1.34390272,0.9,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-32.8985,4.7124,15.8863,1.56970831,-4.24399947e-08,-2.05726502,1.42317,1.25646,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-36.9001,-21.4518,15.8863,1.56970887,6.06136144e-07,0.972614547,1.42317,1.25646,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-38.5157,-20.3349,15.886,1.56970946,5.35929822e-07,-2.16559038,1.44002,1.25646,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-42.6203,0.1649,15.8863,1.56970903,3.53585999e-07,-0.539154606,1.42317,1.25646,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-26.6642,-19.8517,15.886,1.56970915,5.45876414e-07,-0.584899663,1.44002,1.25646,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-25.3368,-19.5691,15.8851,1.56970996,8.36600452e-07,0.985896205,1.42317,1.25646,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-38.2524,-21.6969,15.8851,1.56970927,-3.6215987e-07,-0.594794735,1.42317,1.25646,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-31.5735,5.11,15.8851,1.56970971,3.0605185e-07,2.65851175,1.42317,1.25646,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-25.6023,-18.2338,15.8863,1.56970874,5.80780046e-08,2.55330575,1.42317,1.25646,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-42.9642,1.5049,15.8851,1.56970947,3.31736081e-07,-2.10656343,1.42317,1.25646,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-31.17,3.7956,15.886,1.56971,-8.73058062e-07,1.08771563,1.44002,1.25646,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-41.6377,1.8534,15.886,1.56971077,1.20380854e-06,2.60582197,1.44002,1.25646,1},
{"objects/natural/vegetation/vines/vine_small_f.cgf",-8.9718,4.4431,10.0457,0.000180673905,-0.490791231,2.05678213,0.76,1,1},
{"objects/natural/vegetation/vines/vine_small_f.cgf",-24.6365,-13.7203,3.8224,0.0910837363,-0.672722798,-2.99238121,1,1,1},
{"objects/natural/vegetation/vines/vine_small_f.cgf",-20.4845,-17.857,5.0054,3.093967,-0.0173867167,-2.98538698,1,1,1},
{"objects/natural/vegetation/vines/vine_small_f.cgf",-10.9202,3.8742,11.0566,-0.00680651298,0.757804117,-2.97074537,0.76,1,1},
{"objects/natural/vegetation/vines/vine_small_f.cgf",-11.026,3.8862,12.0539,-0.00153947088,0.157146507,-2.81023412,0.76,1,1},
{"objects/natural/vegetation/vines/vine_small_f.cgf",-9.9428,4.2619,10.709,-0.00153947088,0.157146507,-2.81023412,0.76,1,1},
{"objects/natural/vegetation/vines/vine_small_f.cgf",-10.7338,4.0012,12.7879,0.0275518382,0.120335946,-2.75251559,0.76,1,1},
{"objects/natural/vegetation/vines/vine_small_f.cgf",-11.7197,3.7817,12.4112,0.0125301749,1.25669966,-2.8146745,0.76,1,1},
{"objects/natural/vegetation/vines/vine_small_f.cgf",-10.0412,4.2975,10.8978,0.047436358,1.25669908,-2.81467547,0.76,1,1},
{"objects/natural/vegetation/vines/vine_small_f.cgf",-28.3351,-20.4622,10.0452,-9.39511234e-07,1.22450389,-2.98951044,0.59758,0.59758,0.75294},
{"objects/natural/vegetation/vines/vine_small_f.cgf",-26.6091,-19.3336,5.1453,-2.02321967e-07,0.87543632,-2.98950987,1.6354,1.6354,1.6354},
{"objects/natural/vegetation/vines/vine_small_c.cgf",-26.4125,-14.4844,1.3257,0.131209977,0.0366776724,-2.34920908,1,1,1},
{"objects/natural/vegetation/vines/vine_small_c.cgf",-26.4337,-14.3777,3.3426,0.131209977,0.0366776724,-2.34920908,1,1,1},
{"objects/natural/vegetation/vines/vine_small_c.cgf",-26.1801,-14.5189,1.2236,0.131209977,0.0366776724,-2.34920908,1,1,1},
{"objects/natural/vegetation/vines/vine_small_c.cgf",-9.2284,3.8554,5.9329,0.0790534176,-0.0208514528,2.72250714,0.76,1,1},
{"objects/natural/vegetation/vines/vine_small_c.cgf",-26.0856,-18.3502,9.8951,0.0576040214,0.0174236391,-1.32544551,1,1,1.19},
{"objects/natural/vegetation/vines/vine_small_c.cgf",-26.6035,-14.43,4.1153,0.126107124,-0.051623351,-1.69165329,1,1,1},
{"objects/natural/vegetation/vines/vine_small_g.cgf",-25.3884,-19.6856,4.8565,1.54948306,0.0263114718,1.79740972,1,1,1},
{"objects/natural/vegetation/vines/vine_small_g.cgf",-25.5045,-19.5071,5.0657,1.58438948,0.0263113168,1.79740934,1,1,1},
{"objects/natural/vegetation/vines/vine_small_g.cgf",-21.3161,-18.064,5.0104,1.58204449,0.0273958959,1.71011696,1,1,1},
{"objects/natural/vegetation/vines/vine_small_g.cgf",-25.588,-18.8499,4.953,1.58438948,0.0263113168,1.79740934,1,1,1},
{"objects/natural/vegetation/vines/vine_small_g.cgf",-21.2348,-18.615,5.0088,1.58108042,0.0277725413,1.67519979,1,1,1},
{"objects/natural/vegetation/vines/vine_small_g.cgf",-25.283,-19.2598,4.8504,1.54948306,0.0263114718,1.79740972,1,1,1},
{"objects/natural/vegetation/vines/vine_small_g.cgf",-21.1806,-17.897,4.9558,1.55907258,-0.0271958407,-1.41401663,1,1,1},
{"objects/natural/vegetation/vines/vine_small_g.cgf",-9.7261,4.3371,12.5007,-0.0015208013,-0.0173876965,-2.80996552,0.76,1,1},
{"objects/natural/vegetation/vines/vine_small_g.cgf",-9.3329,4.8139,12.876,-0.0171873519,0.00302998101,-1.15194245,0.76,1,1},
{"objects/natural/vegetation/vines/vine_small_g.cgf",-28.1149,-20.1351,9.5887,0,0,-1.64061043,1,1,1},
{"objects/natural/vegetation/vines/vine_small_g.cgf",-25.8866,-18.3514,5.9767,0.128041828,-1.28993908,-1.44383332,0.84,0.84,0.84},
{"objects/natural/vegetation/vines/vine_small_g.cgf",-25.9893,-19.4896,5.5746,0.291280251,1.13355723,-2.70649233,1,1,0.63},
{"objects/natural/vegetation/vines/vine_small_g.cgf",-26.1105,-16.973,5.2575,0.0708935151,-0.244865168,-1.32772201,0.84,0.84,0.84},
{"objects/natural/vegetation/vines/vine_small_g.cgf",-27.7457,-19.6827,10.3939,0,-0,-2.80997945,1,1,1},
{"objects/natural/vegetation/vines/vine_small_g.cgf",-25.7416,-19.3006,7.0729,0.0349059891,0.0523609836,-2.8099808,1,1,1},
{"objects/natural/vegetation/vines/vine_small_g.cgf",-26.0087,-17.7344,5.5335,0.0562578033,-0.889920294,-1.36448755,0.84,0.84,0.84},
{"objects/natural/vegetation/vines/vine_small_g.cgf",-28.1757,-20.5462,9.6897,0,-0,-2.77507261,1,1,0.76},
{"objects/natural/vegetation/vines/vine_small_g.cgf",-28.1041,-19.9796,9.1286,0,0,-1.64061043,1,1,1},
{"objects/natural/vegetation/vines/vine_small_g.cgf",-26.3212,-17.4786,8.2687,0.00927717316,-0.226230208,-1.34813847,1,1,0.76},
{"objects/natural/vegetation/vines/vine_small_g.cgf",-27.7457,-19.6827,12.9605,0,-0,-2.80997945,1,1,1},
{"objects/natural/vegetation/vines/vine_small_g.cgf",-28.53,-20.6822,12.9673,3.14159225,-0.0174523946,0.366518164,1,1,0.76},
{"objects/natural/vegetation/vines/vine_small_g.cgf",-25.7166,-19.2718,6.288,0.0338600346,-6.03126432e-07,-2.23402182,1,1,1},
{"objects/natural/vegetation/vines/vine_small_g.cgf",-26.1255,-18.3631,9.0394,0.00940245385,-0.278588074,-1.34864244,1,1,0.76},
{"objects/natural/vegetation/vines/vine_small_d.cgf",-11.1132,3.9409,10.6406,-2.25273289,1.38774304,1.12468473,0.76,1,1},
{"objects/natural/vegetation/vines/vine_small_d.cgf",-13.361,3.1223,15.1724,-3.00018745,-1.13960899,0.215587837,0.76,1,1},
{"objects/natural/vegetation/vines/vine_small_d.cgf",-27.007,-19.5008,6.9453,-1.91769518e-06,1.33445222,-2.98951159,1,1,1},
{"objects/natural/vegetation/vines/vine_mid_f.cgf",-25.2121,-14.1851,1.4386,0.319471662,-0.0687505543,-2.87937616,1,1,1},
{"objects/natural/vegetation/vines/vine_mid_f.cgf",-19.9184,-17.7261,4.9241,3.01407765,0.0464416259,-3.0086051,1,1,1},
{"objects/natural/vegetation/vines/vine_mid_f.cgf",-23.9713,-18.9451,4.9578,1.6528038,0.029130417,-3.00638448,1,1,1},
{"objects/natural/vegetation/vines/vine_mid_f.cgf",-22.594,-18.0452,4.4968,3.01415982,0.0291301428,-3.00638575,1,1,1},
{"objects/natural/vegetation/vines/vine_mid_f.cgf",-25.517,-18.1248,2.4442,0.347707449,0.0887709556,0.0669239737,1,1,1},
{"objects/natural/vegetation/vines/vine_mid_f.cgf",-22.3725,-18.0665,4.895,2.87453352,0.0291311485,-3.00638609,1,1,1},
{"objects/natural/vegetation/vines/vine_mid_f.cgf",-18.2785,-17.0723,0.7885,0.352119324,0.0872133857,0.122306235,1,1,1},
{"objects/natural/vegetation/vines/vine_mid_f.cgf",-26.016,-13.8775,6.4904,-3.12420598,0.00152092266,0.16634319,1,1,1},
{"objects/natural/vegetation/vines/vine_mid_f.cgf",-24.5402,-18.0294,1.9327,0.354681822,0.0527166878,0.165492891,1,1,1},
{"objects/natural/vegetation/vines/vine_mid_f.cgf",-21.6525,-18.7632,4.9506,1.6528038,0.029130417,-3.00638448,1,1,1},
{"objects/natural/vegetation/vines/vine_mid_f.cgf",-23.6227,-17.7025,1.4185,0.354681822,0.0527166878,0.165492891,1,1,1},
{"objects/natural/vegetation/vines/vine_mid_f.cgf",-21.1676,-17.3726,1.1552,0.354681822,0.0527166878,0.165492891,1,1,1},
{"objects/natural/vegetation/vines/vine_mid_f.cgf",-19.0882,-18.3055,5.0176,1.6528038,0.029130417,-3.00638448,1,1,1},
{"objects/natural/vegetation/vines/vine_mid_f.cgf",-29.6549,-20.6602,13.076,3.14159265,-0,0.209438567,1,1,1},
{"objects/natural/vegetation/vines/vine_mid_f.cgf",-26.5698,-15.6202,4.9187,3.14159176,-0.0174530199,1.82439295,1,1,1},
{"objects/natural/vegetation/vines/vine_mid_f.cgf",-29.7714,-20.0494,13.8341,2.443462,-1.54890009e-07,0.209440334,1,1,1},
{"objects/natural/vegetation/vines/vine_mid_f.cgf",-26.5725,-15.6085,3.7068,0,0,-1.31719937,1,1,1},
{"objects/natural/vegetation/vines/vine_small_a.cgf",-26.3093,-19.4246,5.5479,3.10548264,0.0528315513,0.192574483,1,1,1},
{"objects/natural/vegetation/vines/vine_small_a.cgf",-25.5713,-19.4761,5.4093,3.06301261,-0.0277679441,0.0776567736,1.23,1.23,1.23},
{"objects/natural/vegetation/vines/vine_small_a.cgf",-24.7772,-19.3953,5.666,3.06301261,-0.0277679441,0.0776567736,1.23,1.23,1.23},
{"objects/natural/vegetation/vines/vine_small_a.cgf",-24.3505,-19.409,5.0828,3.04121999,-0.671167152,0.138022741,0.861,0.861,0.861},
{"objects/natural/vegetation/vines/vine_small_a.cgf",-26.0435,-17.649,5.6477,3.14159176,-0.0174530199,1.82439295,1,1,1},
{"objects/natural/vegetation/vines/vine_small_a.cgf",-28.2001,-20.2816,13.3232,3.14067624,0.104744544,1.75458744,1,1,1},
{"objects/natural/vegetation/vines/vine_small_a.cgf",-29.714,-19.7151,13.9105,2.23399666,0.000913965483,0.201244746,1,1,1},
{"objects/natural/vegetation/vines/vine_small_a.cgf",-25.7765,-18.6797,7.7938,3.14159176,-0.0174530199,1.82439295,1,1,1},
{"objects/natural/vegetation/vines/vine_small_a.cgf",-28.525,-19.4009,14.2686,2.41601244,0.380385613,0.596784591,1,1,1},
{"objects/natural/vegetation/vines/vine_small_a.cgf",-28.9315,-19.6119,14.1022,2.33871693,0.000912914865,0.201244476,1,1,1},
{"objects/natural/vegetation/vines/vine_small_a.cgf",-26.2184,-16.9764,6.0065,3.14159176,-0.0174530199,1.82439295,1,1,1},
{"objects/natural/vegetation/vines/vine_small_a.cgf",-28.8009,-20.4341,13.6887,3.03684876,0.000912888098,0.201245392,1,1,1},
{"objects/natural/vegetation/vines/vine_small_a.cgf",-29.3205,-19.4761,14.3057,2.33871693,0.000912914865,0.201244476,1,1,1},
{"objects/natural/vegetation/vines/vine_small_e.cgf",-26.1571,-14.1714,0.475,0.129310481,-0.891484044,-3.10243426,1,1,1},
{"objects/natural/vegetation/vines/vine_small_e.cgf",-25.143,-13.9559,2.243,0.113109264,-0.770200818,-3.08053708,1,1,1},
{"objects/natural/vegetation/vines/vine_small_e.cgf",-24.7323,-13.9219,2.3789,0.149772878,-0.63136729,-3.06107713,1,1,1},
{"objects/natural/vegetation/vines/vine_small_e.cgf",-25.6863,-14.0389,2.9875,0.100530513,-0.631365559,-3.0610775,1,1,1},
{"objects/natural/vegetation/vines/vine_small_e.cgf",-26.1586,-17.3594,5.2717,0.049893345,-0.539786575,-1.36240835,0.87,0.87,0.87},
{"objects/natural/vegetation/vines/vine_small_e.cgf",-26.0482,-17.3763,4.0873,0.049893345,-0.539786575,-1.36240835,0.87,0.87,0.87},
{"objects/natural/vegetation/vines/vine_small_e.cgf",-26.2516,-17.6465,9.0182,0.050891547,-0.228181762,-1.31901911,0.87,0.87,0.87},
{"objects/natural/vegetation/vines/vine_small_e.cgf",-26.1557,-17.6461,4.9041,0.021309178,-0.60891488,-1.37403814,1,1,1},
{"objects/natural/vegetation/vines/vine_small_e.cgf",-26.2912,-17.6905,10.0176,0.0500684084,-0.141025972,-1.31454178,0.87,0.87,0.87},
{"objects/natural/vegetation/vines/vine_small_e.cgf",-25.8151,-18.0545,6.4959,0.137159815,-0.539786352,-1.36240886,0.87,0.87,0.87},
{"objects/natural/vegetation/vines/vine_small_e.cgf",-25.8339,-18.2989,7.2149,0.143481034,-0.608915172,-1.3740377,1,1,1},
})
addBuilding("vlasska_12_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/vlasska_12_house.cgf",0,0,0.0852,0,0,0,1,1,1},
{"objects/intermediates/elements/window_vlasska-a.cgf",14.5345,13.2056,9.1657,1.57119788,7.0520848e-07,1.67192645,0.92752,0.92752,0.92752},
{"objects/intermediates/elements/window_vlasska-a.cgf",12.7835,14.6164,9.1657,1.5711928,-2.40156013e-07,-3.0404644,0.92752,0.92752,0.92752},
{"objects/intermediates/elements/window_vlasska-a.cgf",13.1135,11.4607,9.1657,1.57119563,-3.8311202e-07,0.101128249,0.92752,0.92752,0.92752},
{"objects/intermediates/elements/window_vlasska-a.cgf",14.1986,12.0471,9.1657,1.57119294,1.12734715e-06,0.886526187,0.92752,0.92752,0.92752},
{"objects/intermediates/elements/window_vlasska-a.cgf",13.9634,14.2713,9.1657,1.57119578,-3.55148281e-07,2.45732295,0.92752,0.92752,0.92752},
{"objects/intermediates/elements/window_vlasska-b.cgf",12.0545,16.9166,8.3372,1.56489101,-9.96699537e-08,1.66325464,1.33863,1.33863,1.33863},
{"objects/intermediates/elements/window_vlasska-b.cgf",7.5293,20.408,8.3372,1.57079915,-1.75523952e-07,-3.01739866,1.39043,1.39043,1.39043},
{"objects/intermediates/elements/window_vlasska-b.cgf",3.1486,13.941,8.3372,1.57079633,0,-1.47123319,1.39043,1.39043,1.39043},
{"objects/intermediates/elements/window_vlasska-b.cgf",12.8609,9.0254,8.3372,1.56489101,-9.96699537e-08,1.66325464,1.39043,1.39043,1.39043},
{"objects/intermediates/elements/doorway_townhouse-a_100.cgf",13.7905,3.1641,1.6,1.57079633,0,1.67519972,1,1,1},
{"objects/intermediates/elements/window_blocks_b_100.cgf",10.82,-12.5424,1.9263,1.48150776,0.00171084446,0.00619621258,1,1,1},
{"objects/intermediates/elements/window_blocks_b_100.cgf",-6.3225,-12.5239,1.9625,1.48150668,0.00171184284,0.0191140244,1,1,1},
{"objects/intermediates/elements/window_blocks_b_100.cgf",2.247,-12.7249,1.9805,1.4815064,0.00171122894,-0.0302728665,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-7.2126,9.024,2.2874,1.57079915,-1.65315976e-07,-3.02462994,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",14.4174,-1.7225,1.5298,1.47380509,1.48574476e-06,1.71766879,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-12.0663,8.4537,2.2874,1.57079915,-1.65315976e-07,-3.02462994,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-16.0101,3.8283,2.2874,1.57079633,0,-1.45384771,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-15.1802,-3.0457,2.2874,1.57079633,0,-1.45384771,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-0.2161,9.846,2.2874,1.57079915,-1.65315976e-07,-3.02462994,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/wallpainting_vlasska_12.cgf",0,0,0.0852,0,0,0,1,1,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-3.3728,9.1026,7.307,-1.57112356,0.00291842651,-3.02131233,1.36619,1.65391,1.55147},
{"objects/intermediates/elements/window_halftimber_c.cgf",15.2588,-9.785,7.3,1.57046794,9.87880492e-07,1.67429654,1.36619,1.73733,1.55147},
{"objects/intermediates/elements/window_halftimber_c.cgf",-0.9875,-12.1187,7.3174,1.57046823,9.19819919e-07,3.13857896,1.36619,1.71904,1.55147},
{"objects/intermediates/elements/window_halftimber_c.cgf",0.0964,9.4874,7.3156,1.57046763,-9.92640626e-07,0.11450357,1.31491,1.71847,1.55147},
{"objects/intermediates/elements/window_halftimber_c.cgf",5.9739,-12.1424,7.3289,1.57047106,9.24081919e-07,3.13857896,1.36619,1.69056,1.55147},
{"objects/intermediates/elements/window_halftimber_c.cgf",-4.5602,-12.1162,7.2914,-1.57112377,0.00291905658,0.00917356857,1.36619,1.71904,1.55148},
{"objects/intermediates/elements/window_halftimber_c.cgf",-9.8271,-12.0877,7.3069,1.57046964,8.42979601e-08,-3.13241862,1.31491,1.71903,1.55148},
{"objects/intermediates/elements/window_halftimber_c.cgf",-16.1466,5.3397,7.3074,1.57046983,3.10412164e-07,-1.45857742,1.29487,1.71903,1.55148},
{"objects/intermediates/elements/window_halftimber_c.cgf",-14.8041,-6.5438,7.3074,-1.57112282,3.10412164e-07,1.68301523,1.26918,1.71903,1.55148},
{"objects/intermediates/elements/window_halftimber_c.cgf",2.47,-12.1305,7.2897,-1.57112377,0.00291905658,0.00917356857,1.36619,1.66756,1.55148},
{"objects/intermediates/elements/window_halftimber_c.cgf",-14.4331,-9.9746,7.3074,1.57046878,1.01373083e-06,-1.44852913,1.29903,1.71904,1.55148},
{"objects/intermediates/elements/window_halftimber_c.cgf",-15.5911,0.2653,7.3074,-1.57112282,3.10412164e-07,1.68301523,1.31238,1.71903,1.55147},
{"objects/intermediates/elements/window_halftimber_c.cgf",-10.3739,8.2757,7.3255,-1.57112419,0.00291782194,-3.03540357,1.36619,1.6539,1.55147},
{"objects/intermediates/elements/window_halftimber_c.cgf",-13.8673,7.8593,7.33,1.57046886,-7.06499893e-07,0.13399229,1.31491,1.66572,1.55147},
{"objects/intermediates/elements/window_halftimber_c.cgf",13.8653,2.4871,7.3055,-1.57112459,0.00291963617,-1.45199985,1.36619,1.6699,1.55147},
{"objects/intermediates/elements/window_halftimber_c.cgf",9.512,-12.1269,7.3164,-1.57112333,0.0029182749,-0.00409321868,1.36619,1.6699,1.55147},
{"objects/intermediates/elements/window_halftimber_c.cgf",13.0074,-12.1442,7.3294,1.57046823,7.20592135e-07,-3.1372001,1.36619,1.67179,1.55148},
{"objects/intermediates/elements/window_halftimber_c.cgf",-15.2085,-3.1818,7.3074,1.57046878,-6.31779668e-07,-1.45857648,1.33341,1.71903,1.55148},
{"objects/intermediates/elements/window_halftimber_c.cgf",14.2436,-1.0308,7.3157,1.57046983,3.66971658e-07,1.6833617,1.36619,1.65228,1.55147},
{"objects/intermediates/elements/window_halftimber_c.cgf",-6.8966,8.7041,7.33,1.57046771,4.19024298e-07,0.114502158,1.31491,1.66572,1.55147},
{"objects/intermediates/elements/window_halftimber_c.cgf",14.857,-6.2724,7.3055,-1.57112309,0.00291942779,-1.46891162,1.36619,1.66991,1.55148},
})
addBuilding("vlasska_13_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/vlasska/vlasska_13_house.cgf",0,0,0.0276,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-h_60.cgf",0.2181,4.2724,1.6242,1.57079633,0,-3.13967781,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-b_60.cgf",0.0662,-2.7426,1.498,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",7.6415,-2.7426,2.6956,1.57079774,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",7.3948,4.2937,2.6158,1.57079633,0,-3.13792136,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",3.7464,-2.7426,2.6956,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-3.591,-2.7426,2.6956,1.57079774,0,-0,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",-7.2596,-2.7426,2.6956,1.57078218,-1.99999876e-11,-2.82842625e-06,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",4.1293,4.2862,2.598,1.57079633,0,-3.138125,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-9.9614,0.1768,2.8587,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-6.5756,4.2599,2.8587,1.57079633,0,-3.13834845,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",10.1413,-0.1768,2.8587,1.57079633,0,1.57079633,1,1,1},
})
addBuilding("zdar_bandit_camp_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/zdar/zdar_bandit_camp_house.cgf",0,0,0.0163,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",3.7312,0.9008,0.0223,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-0.1567,-1.1951,0.0223,1.57079633,-0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",1.8435,3.1619,0.0223,1.57079633,-0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",1.519,8.6714,1.2886,-1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",-1.6816,8.6714,1.2886,-1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",-1.3386,-7.0708,1.2886,-1.57079633,0,-3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",-3.7972,6.7577,1.2886,-1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",-3.7972,0.7419,1.2886,-1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",3.7426,6.7853,1.2886,-1.57079633,0,-1.57079633,1,1,1},
})
addBuilding("zelejov_01_house_a","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/zelejov/zelejov_01_house_a.cgf",0,0,0.1018,0,0,0,1,1,1},
{"objects/intermediates/elements/chimney_c.cgf",1.8488,0.3606,3.6479,0,0,-1.55334189,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d_half-white.cgf",2.0985,-2.5144,0.7444,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d_half-white.cgf",-3.6696,-0.5512,0.7919,1.57079633,0,1.57079633,1,1.07085,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d.cgf",0.9499,6.1791,3.7472,1.57078132,9.62444705e-07,-1.57580333,1,1.04023,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d.cgf",-1.8299,3.0126,0.7444,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d.cgf",-3.9496,8.7014,3.6834,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",-3.9645,5.3933,4.3005,1.57079633,0,-1.57079633,0.94891,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",-3.9645,6.4631,1.3168,1.57079633,0,-1.57079633,0.94891,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",4.0504,-1.3508,1.4294,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",-1.5116,10.8946,1.4758,1.57079633,0,3.14159265,0.94891,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",-3.9645,8.7304,1.3168,1.57079633,0,-1.57079633,0.94891,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",-0.3753,11.1341,4.0933,1.57079633,0,3.14159265,0.94891,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",-3.9645,-5.5209,1.3168,1.57079633,0,-1.57079633,0.94891,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",1.473,10.8946,1.4758,1.57079633,0,3.14159265,1.00465,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",-1.4852,-7.6036,1.544,1.57080481,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",4.229,6.0397,4.4961,1.57080433,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",4.0467,-5.8391,1.5556,1.57080433,0,1.57079633,1,1,1},
})
addBuilding("zidovska_01_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/zidovska/zidovska_01_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/window_plaster_a-frame_100.cgf",2.1781,7.3683,3.8484,1.57079633,0,1.58617847,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-full-plaster.cgf",2.0969,12.8703,4.2274,1.57079732,-1.00672743e-06,1.58429743,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",3.2892,0.2878,1.3478,1.57079633,0,0.0153811355,1,1,0.88008},
{"objects/intermediates/elements/doorway_plaster_b.cgf",1.9949,7.9505,1.1652,1.57079633,0,1.58617847,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",2.048,4.4997,1.4788,1.57079633,0,1.58617847,1,1,1},
{"objects/intermediates/elements/window_timber_c-darker.cgf",-2.0351,0.4185,4.4036,1.57004676,-2.88369822e-07,0.0180979337,1,1,1},
{"objects/intermediates/elements/window_timber_c-darker.cgf",0.3932,0.4625,4.4036,1.57004676,-2.88369822e-07,0.0180979337,1,1,1},
{"objects/intermediates/elements/window_timber_c-darker.cgf",-0.9191,0.4397,5.7513,1.57004676,-2.88369822e-07,0.0180979337,1,1,1},
})
addBuilding("zidovska_03_tavernsolomon","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/zidovska/zidovska_03_tavernsolomon.cgf",0,0,6.1343,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/zidovska/zidovska_03_tavernsolomon_int.cgf",0,0,6.1343,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/zidovska/zidovska_03_tavernsolomon_int_cellar.cgf",0,0,6.1343,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/zidovska/zidovska_03_tavernsolomon_int_b.cgf",0,0,6.1343,0,0,0,1,1,1},
{"objects/intermediates/elements/window_roof_a.cgf",-7.1184,6.8837,15.0644,-0.959930837,6.74280094e-07,1.57568269,1,1,1},
{"objects/intermediates/elements/window_roof_a.cgf",-7.0835,-3.8716,15.0644,-0.959930837,6.74280094e-07,1.57568269,1,1,1},
{"objects/intermediates/elements/stairs_350_b.cgf",5.3315,0.9277,5.5739,0,-0,-3.13670465,1,1.4688,1},
{"objects/intermediates/elements/doorway_bastion_kh_a_100.cgf",-7.2628,6.0948,2.207,1.57079208,0,0,1,1,0.64686},
{"objects/intermediates/elements/window_plaster_a-prison_25.cgf",-3.6382,10.7937,7.3514,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_blocks_a.cgf",-0.006,1.5746,7.2584,1.57140533,-9.65590942e-07,1.57068333,1,1,1},
{"objects/intermediates/elements/doorway_blocks_a.cgf",-8.5976,-1.4904,1.2475,1.57079633,0,-1.57109233,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-a_60.cgf",1.3779,-11.029,7.7565,1.5698983,-1.05416846e-06,0.000801859839,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-1.4037,6.0714,9.2879,1.57079916,-1.43599874e-09,0.00101540494,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60-beige.cgf",-5.534,-11.0333,9.6672,1.57236469,-5.21230036e-07,0.000664680205,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60-beige.cgf",-3.0655,-11.0317,9.6619,1.57306048,6.40929614e-07,0.000683066121,1,1,1},
{"objects/intermediates/elements/doorway_wooden_a_60.cgf",-5.321,-0.0092,6.1813,1.56532612,-8.67064133e-07,0.00485360661,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60-beige.cgf",-0.0004,8.4308,9.9467,1.56992633,3.47129879e-07,1.57159433,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60-beige.cgf",-2.696,-11.0325,7.6347,1.56992659,3.46860155e-07,0.000797616573,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60-beige.cgf",-3.377,6.7314,3.4367,1.5697385,3.9494359e-07,-3.14084595,0.75247,0.75247,1.06254},
{"objects/intermediates/elements/window_townhouse-i_60-beige.cgf",-6.3248,-11.0353,7.6428,1.5697385,3.9494359e-07,0.000746704286,1,1,1},
{"objects/intermediates/elements/window_castle_b.cgf",0.0021,8.1967,7.3758,1.57142433,2.49943936e-07,1.57000033,0.63935,0.49428,0.59018},
{"objects/intermediates/elements/doorway_timber_timbered-wall-c-halfwhite.cgf",2.7696,-4.8881,7.2565,1.57053033,-2.65999889e-10,1.57079433,1,1,1},
{"objects/intermediates/elements/doorway_wooden_b.cgf",4.6224,-3.9095,10.2903,1.56779112,3.16672211e-07,3.13992105,1,1,1},
{"objects/intermediates/elements/doorway_wooden_b.cgf",6.3662,-0.0228,10.2903,1.56779112,3.16672211e-07,3.13992105,1,1,1},
{"objects/intermediates/elements/doorway_wooden_b.cgf",-3.8512,4.0626,6.3175,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_plaster_b.cgf",2.1027,-11.0175,10.8694,1.57011609,2.37614132e-07,0.000698621668,0.79288,0.73554,0.79288},
{"objects/intermediates/elements/window_plaster_b.cgf",5.3568,-11.0148,10.8727,1.57011609,2.37614132e-07,0.000698621668,0.79288,0.73554,0.79288},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-0.006,5.4584,9.795,1.57417633,-6.03567571e-07,1.57352033,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",5.1249,-11.0242,8.0143,1.5741763,1.05370034e-06,0.00272378228,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",1.3984,-0.0209,11.7713,1.5741763,-3.62900118e-07,-3.13886746,1,1,0.3992},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",5.6861,-0.0199,7.7443,1.5741763,-3.62900118e-07,-3.13886746,1,1,1},
})
addBuilding("zidovska_04_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/zidovska/zidovska_04_house.cgf",0,0,0.0149,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a-beige.cgf",4.659,0.201,1.2963,1.55679243,8.32919978e-07,0.030820511,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a-beige.cgf",-6.3689,11.2912,1.1289,1.55679079,-4.05016301e-07,-1.39612803,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a-beige.cgf",-4.2538,9.8493,1.2467,1.56870533,-0.000571793504,-3.10541023,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",-5.8449,8.494,4.7747,1.57078437,1.00824014e-06,-1.40255798,0.85692,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",-2.3858,-0.1214,4.9616,1.57078498,-1.14576092e-06,0.0473905073,0.91072,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",-2.5192,9.9393,4.7746,1.57078502,2.62303786e-07,-3.09521928,0.85692,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",-5.3968,5.8553,4.7747,1.57078437,1.00824014e-06,-1.40255798,0.89295,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",-0.3719,-0.0259,5.8496,1.57078498,-1.14576092e-06,0.0473905073,0.94966,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",1.8634,0.0801,4.9616,1.57078498,-1.14576092e-06,0.0473905073,0.90308,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",-5.6119,7.1218,5.9038,1.57078437,1.00824014e-06,-1.40255798,0.86961,1,1},
})
addBuilding("zidovska_06_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/zidovska/zidovska_06_house.cgf",0,0,0.1504,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/zidovska/zidovska_06_house_balcony.cgf",0,0,0.1504,0,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-half-white.cgf",3.2178,0.414,1.7686,1.54779705,-4.03476379e-07,-3.09968789,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",-3.9975,-0.6485,5.104,1.57812658,-1.08060099e-06,0.0593396291,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",-2.1763,7.8494,5.0544,1.563468,-8.29236515e-05,-3.09358195,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",1.8581,-0.2107,5.104,1.57812658,-1.08060099e-06,0.0593396291,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-half-white.cgf",3.7558,8.2298,3.2995,1.56603017,-4.8735534e-06,-3.09081533,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-half-white.cgf",-4.4584,7.5262,0.3195,1.56602876,-4.8377345e-06,0.0507772839,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-half-white.cgf",-1.2707,0.2607,0.0297,1.5420762,1.52819937e-08,-3.09096451,1,1,1},
})
addBuilding("zidovska_07_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/zidovska/zidovska_07_house.cgf",0,0,0.2377,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/zidovska/zidovska_07_house_balcony.cgf",0,0,0.2377,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a-beige.cgf",-1.9145,8.027,1.3463,1.55469915,-5.52282374e-07,-2.97542258,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a.cgf",0.737,4.2467,1.1327,1.57079633,0,-3.01214414,1,1,1},
{"objects/intermediates/elements/doorway_blocks_a_100.cgf",-0.0113,0.16,1.2475,1.57079774,-1.12785992e-07,0.159673054,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",3.0004,8.7606,5.4029,1.57079633,0,-2.99311095,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",4.1741,-0.222,4.8631,1.57079633,0,0.136855564,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",-1.6265,-0.0677,4.8631,1.57079633,0,0.136855564,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d-dark.cgf",-1.1839,8.1416,4.8666,1.57079633,0,-2.99747844,1,1,1},
})
addBuilding("zidovska_08_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/zidovska/zidovska_08_house.cgf",0,0,0.3907,0,0,0,1,1,1},
{"objects/intermediates/elements/outhouse_castle_a_25.cgf",-1.4152,8.4054,4.8259,1.57079633,0,-2.81877329,1.12577,1.12577,1.12577},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-0.9927,0.1248,1.163,1.57079633,0,0.2971118,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",0.1055,8.5211,1.163,1.57079612,-1.39834317e-06,-2.84167896,1,1,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",1.9784,0.5435,5.2751,1.57079633,0,0.286637311,1,1,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-2.418,-0.7797,5.2751,1.57079772,-2.20010063e-07,0.31241009,1,1,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-4.7817,7.3589,5.2558,1.57079633,0,-2.85339214,1,1,1},
})
addBuilding("zidovska_09_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/zidovska/zidovska_09_house.cgf",0,0,0.0917,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-3.1247,7.9494,0.0223,1.57079633,0,-2.78041962,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-0.3396,0.3671,0.0223,1.57079633,0,0.361173032,1,1,1},
{"objects/intermediates/elements/window_timber_g.cgf",0.8699,9.4505,1.6613,1.57129925,-1.25444225e-06,-2.78041823,1,1,1},
{"objects/intermediates/elements/window_timber_g.cgf",3.5227,1.8251,1.8027,1.57129812,3.91189632e-07,0.361172778,0.85435,0.85435,1},
})
addBuilding("zidovska_11_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/zidovska/zidovska_11_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-6.85,4.4978,1.1247,1.57079633,0,-1.20345841,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",2.4553,8.1141,1.116,1.57079633,0,1.93549817,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",0.4381,5.3595,1.2386,1.57079655,1.39614508e-06,-2.82155117,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",2.5716,7.5902,4.7436,1.57079516,-8.04172383e-07,-1.2096925,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-2.6543,-0.0777,4.8017,1.57079633,0,0.356458455,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",1.7637,9.7067,4.7436,1.57079516,-8.04172383e-07,-1.2096925,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-9.1823,6.0815,4.7436,1.57079516,-8.04172383e-07,-1.2096925,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",0.8997,12.0171,4.7436,1.57079516,-8.04172383e-07,-1.2096925,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",2.5095,1.8702,4.8017,1.57079633,0,0.356458455,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-8.1584,7.9065,1.6405,1.57079633,0,-1.20427825,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.7189,0.7778,1.6389,-1.57074721,1.56108076,-2.76308026,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",0.4558,1.0804,4.8017,1.57079633,0,0.356458455,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-10.3224,9.1003,4.7436,1.57079516,-8.04172383e-07,-1.2096925,1,1,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",4.7249,3.3299,4.941,1.57079633,0,1.94694202,1,1,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",4.282,2.3033,4.941,1.57079633,0,0.332408876,1,1,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",1.2092,11.378,1.6805,1.57079633,0,1.93549817,1,1,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",4.7205,2.7381,4.941,1.57079633,0,1.16993188,1,1,1},
})
addBuilding("zidovska_12_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/zidovska/zidovska_12_house.cgf",0,0,0.1296,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_blocks_b.cgf",-4.2935,0.9415,1.2491,1.56799051,3.04919704e-08,0.00707815715,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-k_60.cgf",-4.0728,4.6419,1.8618,1.57079597,0.0056045357,-0.000128694951,1,1,1.60216},
{"objects/intermediates/elements/window_townhouse-g_60_noglass.cgf",0.6552,4.5729,8.7699,1.56841195,-8.34634925e-07,-0.00663126694,0.84978,0.84978,1},
{"objects/intermediates/elements/window_townhouse-g_60_noglass.cgf",-7.1883,7.1517,7.1033,1.56841131,1.09247464e-06,-1.57742735,1,1,1},
{"objects/intermediates/elements/window_townhouse-g_60_noglass.cgf",5.9895,4.5742,8.7699,1.56841195,-8.34634925e-07,-0.00663126694,0.84978,0.84978,1},
{"objects/intermediates/elements/window_townhouse-g_60_noglass.cgf",-7.153,12.4824,7.1033,1.56841131,1.09247464e-06,-1.57742735,1,1,1},
{"objects/intermediates/elements/window_townhouse-g_60_noglass.cgf",-4.2505,4.5523,8.7701,1.56841195,-8.34634925e-07,-0.00663126694,0.84978,0.84978,1},
{"objects/intermediates/elements/window_castle_b.cgf",4.9877,0.7069,3.1073,1.5270682,-3.92699751e-08,-6.64830479e-05,1,1,0.83648},
{"objects/intermediates/elements/window_townhouse-j.cgf",-7.9029,10.0157,3.2145,1.56698232,4.74396097e-07,-1.57159633,1,1,1},
})
addBuilding("zidovska_13_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/zidovska/zidovska_13_house.cgf",0,0,2.6308,0,0,0,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",3.9323,6.9585,6.6747,1.57079633,0,1.8710006,1,0.76639,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",4.2944,5.7891,6.6747,1.57079633,0,1.8710006,1,0.76639,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",3.2317,9.2224,6.6747,1.57079633,0,1.8710006,1,0.76641,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",2.9042,10.2803,6.6747,1.57079633,0,1.8710006,1,0.76641,1},
})
addBuilding("zidovska_14_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/zidovska/zidovska_14_house.cgf",0,0,1.182,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a-beige.cgf",1.3823,-0.5994,1.7417,1.57079633,0,-2.82849271,1,1,1},
{"objects/intermediates/elements/doorway_blocks_a.cgf",5.5459,1.8266,1.2677,1.54444013,-3.73840344e-08,2.05714344,1,1,1.29811},
{"objects/intermediates/elements/window_timber_b.cgf",-1.6704,-2.1231,5.1864,1.57079633,0,-1.12000278,1,1,1},
{"objects/intermediates/elements/window_timber_b.cgf",6.4723,-11.9693,4.7366,1.57079633,0,0.657417619,1,1,1},
{"objects/intermediates/elements/window_timber_b.cgf",7.8931,-10.8724,5.884,1.57079633,0,0.657417619,1,1,1},
{"objects/intermediates/elements/window_timber_b.cgf",9.3412,-9.7545,4.7366,1.57079633,0,0.657417619,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",9.6977,-6.3156,5.4672,1.57079633,0,2.11815757,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",8.06,-3.1661,5.4672,1.57079827,-4.59649974e-07,2.03459205,1,1,1},
})
addBuilding("zidovska_15_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/zidovska/zidovska_15_house.cgf",0,0,0.0041,0,0,0,1,1,1},
{"objects/intermediates/elements/window_plaster_a-prison_100.cgf",3.9714,1.3885,0.5488,1.57520428,-1.09824075e-07,-2.63897964,1.66414,1.66414,1},
{"objects/intermediates/elements/window_plaster_a.cgf",-3.6229,-2.9618,1.5902,1.57079633,0,-2.61725229,0.86212,0.95597,1},
{"objects/intermediates/elements/window_plaster_a.cgf",-1.1374,-1.5243,1.5901,1.57079633,0,-2.61725229,0.83393,0.92471,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",1.2491,-0.1448,1.163,1.57079633,0,-2.61732845,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-3.768,-2.7332,4.0649,1.57079633,0,-2.59970728,0.73442,0.69921,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.0333,-0.595,4.0784,1.57079633,0,-2.61763855,0.72995,0.67917,1},
})
addBuilding("zidovska_16_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/zidovska/zidovska_16_house.cgf",0,0,0.3359,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_blocks_a.cgf",0.3599,-14.3141,1.4965,1.57063854,7.16640249e-07,0.516431998,1,1,1},
{"objects/intermediates/elements/doorway_blocks_a.cgf",-0.0745,-0.6731,1.2475,1.57090337,7.3363609e-07,-2.6204786,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",-1.5848,-1.4186,5.9526,1.5799239,-0.000104569215,-2.61256589,0.58642,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",0.0042,-0.5375,4.6774,1.5799239,-0.000104569215,-2.61256589,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",-3.0299,-2.2838,4.6771,1.57101163,1.78180777e-05,-2.62596678,1,1,1},
})
addBuilding("zidovska_17_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/zidovska/zidovska_17_house.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",-1.3043,-1.2592,4.5372,1.57079633,0,-2.61977916,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",5.6228,-0.8427,4.4307,1.5707951,-7.08200044e-07,2.09260939,1,1.15294,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",0.4865,-0.2295,7.027,1.57079633,0,-2.61977916,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",1.8944,0.5799,4.5372,1.57079633,0,-2.61977916,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d.cgf",-4.4219,-3.373,0.8806,1.57079633,0,-2.62292275,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d.cgf",-1.8972,-1.9364,0.8806,1.57079633,0,-2.62292275,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d.cgf",-0.5333,-8.1508,0.8806,1.57079562,1.22299874e-06,-1.05212688,1,1,1},
})
addBuilding("zidovska_18_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/zidovska/zidovska_18_house.cgf",0,0,0.2688,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a.cgf",4.277,-11.6925,1.1203,1.57079633,0,-1.04333497,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",5.3191,2.3404,4.4,1.5701038,-6.97200255e-08,2.89572083,0.92068,0.92068,0.52},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",2.8762,1.2771,4.4407,1.57010235,1.26980061e-08,-2.61798845,1,1,0.42021},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",4.0764,-11.2707,4.5334,1.57010186,4.68886223e-07,-1.04805568,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",1.6145,0.5678,7.1832,1.55163968,-1.3559587e-07,-2.61798625,1,1,0.53},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",0.333,-0.1912,4.3941,1.57010235,1.26980061e-08,-2.61798845,1,1,0.56},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",1.2599,-0.3507,1.9018,1.57079633,0,0.523919127,1,1,1},
})
addBuilding("zidovska_20_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/zidovska/zidovska_20_house.cgf",0,0,0.0821,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a.cgf",4.2535,-7.8486,1.2502,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a.cgf",2.1311,-14.7074,1.131,1.55334406,9.78597821e-07,0.0174536855,1,1,1},
{"objects/intermediates/elements/doorway_timber_a-full-plaster.cgf",-3.814,-10.9421,3.0216,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",1.3507,-0.338,6.0138,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",2.1509,-14.6018,4.3682,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",4.238,-9.6383,4.6336,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",-1.9469,-0.338,4.3496,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",2.4143,-0.338,4.3496,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",-0.9141,-0.338,6.0138,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",0.212,-0.338,4.3496,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a_big-white.cgf",-1.8181,-14.6019,4.4183,1.57079633,0,0,1,1,1},
})
addBuilding("zidovska_24_house","Complete Houses TEST",{
{"objects/manmade/structures/living/houses/unique/kutna_hora/zidovska/zidovska_24_interior.cgf",0,0,0.7017,0,0,0,1,1,1},
{"objects/manmade/structures/living/houses/unique/kutna_hora/zidovska/zidovska_24_house.cgf",0,0,0.7017,0,0,0,1,1,1},
{"objects/manmade/common_fixtures/fireplaces/stove_tiled_c.cgf",-1.6088,0.5278,3.6531,0,0,-1.09955834,0.95,0.95,0.95},
{"objects/manmade/common_fixtures/fireplaces/stove_fireplace_v4.cgf",-1.4056,1.3406,0.0837,0,0,-1.04719795,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a.cgf",-5.7894,-5.0004,1.4597,1.57556259,6.19926308e-07,-1.05423052,1,1,1},
{"objects/intermediates/elements/doorway_blocks_a.cgf",6.6456,1.5508,1.3716,1.57234925,-1.47399959e-09,2.10917602,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",1.4348,-3.0321,4.7001,1.57086036,-6.0336169e-07,-1.04684164,1,0.98363,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-4.7952,-3.1705,4.7231,1.57086046,-1.09027616e-06,0.523955474,1,1,1},
{"objects/intermediates/elements/doorway_blocks_c.cgf",-1.1703,-4.5264,1.3435,1.57078299,4.68326057e-07,2.09461349,1,1,0.6404},
{"objects/intermediates/elements/doorway_blocks_c.cgf",1.8456,-2.6246,1.2189,1.57078299,4.68326057e-07,2.09461349,1,1,0.95301},
{"objects/intermediates/elements/doorway_blocks_c.cgf",-4.1523,0.6559,1.3424,1.5707837,-7.56488628e-07,2.09461471,1,1,0.72862},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",4.7269,4.857,1.8639,1.5742074,6.38416257e-07,2.09593241,1,1,1},
{"objects/intermediates/elements/window_timber_c-halfwhite.cgf",-7.2125,-2.5271,5.1231,1.57906707,8.93639639e-08,-1.04637318,1,1,1},
{"objects/intermediates/elements/window_timber_c-halfwhite.cgf",-5.4138,-5.6856,5.1229,1.57906707,8.93639639e-08,-1.04637318,1,1,1},
{"objects/intermediates/elements/window_timber_c-halfwhite.cgf",-8.6064,-0.1185,5.1231,1.57906707,8.93639639e-08,-1.04637318,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_25.cgf",6.7678,1.3138,4.9759,1.56296207,3.00372762e-06,2.10133561,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_25.cgf",-0.4318,5.8263,4.9456,1.5834341,2.08716147e-07,-2.71220162,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_25.cgf",4.062,6.0019,4.9755,1.56296206,3.33620164e-07,2.10065397,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_25.cgf",5.2716,3.8834,4.9756,1.56296331,-6.08059687e-08,2.08451851,1,1,1},
{"objects/intermediates/elements/window_townhouse-l_25.cgf",-5.403,3.5757,4.9453,1.5834341,2.08716147e-07,-2.71220162,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",2.1487,1.1303,4.6661,1.57072154,-4.39936363e-07,-2.61753597,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",4.3715,6.1104,7.4196,1.60366299,1.07509089e-06,2.09955226,1.1569,1.00001,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-3.3713,4.9071,7.3866,1.63973264,-8.91829541e-07,-2.71940305,1.15518,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",6.7462,2.0459,7.4196,1.60366371,-1.71464261e-07,2.09955347,1.11041,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-7.9358,-1.2397,7.3974,1.56240023,-8.14612258e-07,-1.05110519,1.13185,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",5.5768,4.0475,7.4196,1.60366246,-8.86882278e-07,2.09955416,1.1706,1.00001,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",0.3839,6.5939,7.3866,1.63973571,-5.44639824e-08,-2.71940441,1.15624,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-7.8897,-1.351,1.9188,1.58224865,-6.73071582e-07,-1.04908027,1,1,1.17821},
})
A.categories[#A.categories+1]="Complete Workshops TEST"
addBuilding("barn_a_base","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/barns/barn_a_base.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_big_timber_f_b.cgf",0.0587,-3.9821,0.0612,1.57079774,-0.0013944149,-9.86001263e-10,1,1,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",-2.9536,1.8984,1.7151,1.57079743,0.00607801075,-1.56911632,1,1,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",-2.9554,-1.858,1.7153,-1.57079842,-0.00927808393,1.57771443,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",0.6589,3.9821,1.0529,-1.57079691,-0.0127280508,0.00498097181,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",2.9584,-1.052,1.1946,-1.570786,0.00196500388,-1.57147932,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",2.9585,-1.9929,0.6768,-1.57084949,0.00311628802,-1.56127237,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",2.707,2.2672,1.4342,-1.58660789,-0.00146917082,1.572678,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",-2.9566,-1.1222,0.9243,1.56767595,0.000291801166,-1.56643777,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",-1.3211,3.9822,1.3078,1.57064808,0.00479985462,-3.14149119,1,1,1},
})
addBuilding("barn_big_a","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/barns/barn_big_a.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/climbthrough-window_25_gate-a.cgf",3.5333,-4.6653,1.1385,1.56657829,7.92017765e-07,1.57875836,1,1,1},
{"objects/intermediates/elements/doorway_big_timber_f_b.cgf",3.5383,2.0388,0.1199,1.57079833,-9.89999693e-10,1.57178633,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",3.5426,-6.4844,1.9356,1.56797032,9.89912875e-07,1.57291233,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",-2.4486,-0.5452,1.9633,1.57079633,0,-1.57083233,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",-2.4486,2.5599,1.9633,1.57079633,0,-1.57083233,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",-0.6533,7.9318,1.9364,1.57079633,0,3.14080352,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",3.5426,-1.2229,1.9356,1.56797032,9.89912875e-07,1.57291233,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",-2.4486,-5.4448,1.9392,1.57079633,0,-1.57083233,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",-0.4218,-8.0714,1.8885,1.57079633,0,-0.00274923247,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",3.5426,6.0069,1.9356,1.56797032,9.89912875e-07,1.57291233,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",1.8781,-8.0714,1.8885,1.57079633,0,-0.00274923247,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",1.5467,7.9318,1.9364,1.57079633,0,3.14080352,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",-2.4486,5.1845,1.9633,1.57079633,0,-1.57083233,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",3.2917,-0.1814,1.5413,1.57079633,0,1.57206033,1,1,1},
})
addBuilding("barn_big_a_bull","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/barns/barn_big_a_bull.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_big_timber_f_b.cgf",3.5383,-4.8466,0.1199,1.57079833,-9.89999693e-10,1.57178633,1,1,1},
{"objects/intermediates/elements/doorway_big_timber_f_b.cgf",3.5383,2.0388,0.1199,1.57079833,-9.89999693e-10,1.57178633,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",-2.4486,-5.4448,1.9392,1.57079633,0,-1.57083233,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",-2.4486,2.5599,1.9633,1.57079633,0,-1.57083233,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",3.5426,-1.2229,1.9356,1.56797032,9.89912875e-07,1.57291233,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",-2.4486,-0.5452,1.9633,1.57079633,0,-1.57083233,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",-0.4218,-8.0714,1.8885,1.57079633,0,-0.00274923247,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",-2.4486,5.1845,1.9633,1.57079633,0,-1.57083233,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",1.8781,-8.0714,1.8885,1.57079633,0,-0.00274923247,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",3.5426,6.0069,1.9356,1.56797032,9.89912875e-07,1.57291233,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",1.5467,7.9318,1.9364,1.57079633,0,3.14080352,1,1,1},
{"objects/intermediates/elements/window_timber_d-small-dark.cgf",-0.6533,7.9318,1.9364,1.57079633,0,3.14080352,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",3.2917,-0.1814,1.5413,1.57079633,0,1.57206033,1,1,1},
})
addBuilding("barn_i","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/barns/barn_i.cgf",0,0,0.0021,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",0.0259,1.7088,0.0223,1.57176224,-4.47177671e-07,3.13373385,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",-1.6791,-0.0842,0.1658,1.57071159,0.00294786767,1.5675842,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",0.0013,-3.4503,0.2732,1.57493737,0.00472808769,3.13869056,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",1.9929,-0.0006,0.1658,1.57493678,0.00472864469,1.5675961,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",-1.6876,-0.2472,0.636,1.57071153,0.00294937687,1.57907523,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",-0.3576,-3.4503,1.2665,1.57071142,0.00294851487,3.13868066,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",1.9905,-0.6594,0.636,1.57071959,0.00294788052,1.56758421,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",-1.673,-1.804,0.4204,-1.57088133,-6.48133911e-07,-1.5625173,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",0.5811,-3.4503,0.7483,1.57493455,0.0047280836,3.13869056,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",1.999,-2.1383,0.4204,-1.57087259,-0.00294912775,-1.57400922,1,1,1},
})
addBuilding("barn_s","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/barns/barn_s.cgf",0,0,0.126,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",3.4436,-0.8979,1.1521,1.57079633,0,-0.00147926666,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",4.8147,1.5331,1.0624,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-4.5568,0.5196,1.1552,1.57079633,0,-0.00109742927,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",2.2004,3.1712,1.1191,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",9.9198,4.7186,1.7761,1.57079633,0,3.14159265,0.80185,0.80185,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",12.7034,0.5781,1.7311,1.57079633,0,1.57079633,0.67892,0.67892,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",12.7034,3.0217,1.7305,1.57079633,0,1.57094433,0.7074,0.7074,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-5.0444,4.7186,1.6346,1.57079633,0,3.14159265,0.77105,0.77105,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",3.3697,4.7186,1.647,1.57079633,0,3.14159265,0.67906,0.67906,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",0.0133,4.7186,1.6346,1.57079633,0,3.14159265,0.73384,0.73384,1},
})
addBuilding("barn_t","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/barns/barn_t.cgf",0,0,0.126,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-2.2004,3.1712,1.1191,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-4.8147,1.5331,1.0624,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",4.5568,0.5196,1.1552,1.57079633,0,0.00109742927,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-3.4436,-0.8979,1.1521,1.57079491,1.04600026e-09,0.0014792677,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-9.9198,4.7186,1.7761,1.57079633,0,-3.14159265,0.80185,0.80185,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",5.0444,4.7186,1.6346,1.57079633,0,-3.14159265,0.77105,0.77105,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-3.3697,4.7186,1.647,1.57079633,0,-3.14159265,0.67906,0.67906,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-12.7034,0.5781,1.7311,1.57079633,0,-1.57079633,0.67892,0.67892,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-0.0133,4.7186,1.6346,1.57079633,0,-3.14159265,0.73384,0.73384,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-12.7034,3.0217,1.7305,1.57079633,0,-1.57094433,0.7074,0.7074,1},
})
addBuilding("barn_t_short","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/barns/barn_t_short.cgf",0,0,0.126,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-2.4347,1.5331,1.0624,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-1.0636,-2.9979,1.1521,1.57079491,1.04600026e-09,0.0014792677,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",0.1796,3.1712,1.1191,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",6.9368,-1.5804,1.1552,1.57079633,0,0.00109742927,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-7.5398,4.7186,1.7761,1.57079633,0,-3.14159265,0.80185,0.80185,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-10.3234,2.7154,1.7305,1.57079633,0,-1.57094433,0.7074,0.7074,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",2.3667,4.7186,1.6346,1.57079633,0,-3.14159265,0.73384,0.73384,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",-10.3234,-0.4707,1.7311,1.57079633,0,-1.57079633,0.67892,0.67892,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-0.9897,4.7186,1.647,1.57079633,0,-3.14159265,0.67906,0.67906,1},
{"objects/intermediates/elements/window_halftimber_c.cgf",7.4244,4.7186,1.6346,1.57079633,0,-3.14159265,0.77105,0.77105,1},
})
addBuilding("betabathhouse","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/spa/unique/kutna_hora/betabathhouse.cgf",0,0,0.342,0,0,0,1,1,1},
{"objects/manmade/structures/industrial/spa/unique/kutna_hora/betabathhouse_int.cgf",0,0,0.342,0,0,0,1,1,1},
{"objects/manmade/structures/industrial/spa/unique/kutna_hora/betabathhouse_int_b.cgf",0,0,0.342,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a.cgf",-5.4997,3.4638,1.394,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-h_100.cgf",-11.4997,1.1291,1.603,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-1.8462,6.5096,1.4541,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-9.1438,5.2,1.4621,1.57079633,-0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-9.1438,2.6,1.4621,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-3.3747,4.6,1.4541,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-4.9028,7.6527,1.4621,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_60.cgf",-8.1262,-0.4001,1.7983,1.57079633,-0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-c_60.cgf",-2.0981,-2.836,1.4921,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-11.4978,-6.9392,2.3227,1.57079733,-9.9969891e-07,-1.57139733,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-11.4997,-3.2102,2.3227,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-11.4997,7.6228,2.3227,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",12.5003,-3.0799,1.5691,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",12.5003,-8.0639,1.5492,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",5.5003,7.5824,2.323,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-3.9491,-0.4,2.3227,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d-dark.cgf",-3.3748,4.8499,4.5338,1.57079633,0,-3.13583963,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d-dark.cgf",-5.35,6.064,4.5083,1.57079433,8.85999774e-10,-1.56991033,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d-dark.cgf",-1.5,6.064,4.5128,1.57079833,-8.85999774e-10,-1.56991033,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d-dark.cgf",-8,4.8501,4.5027,1.57079749,-0.000707107445,-3.14088555,1,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",-11.5,6.6,5.1955,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",-8.375,10.6,5.3376,1.57079633,-0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",5.5,6.6,5.1955,1.57079833,-1.99995576e-12,1.57079833,1,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",5.5,7.6,6.2175,1.57079833,-1.99995576e-12,1.57079833,1,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",-11.5,8.6,5.1955,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",-3.375,10.6,5.3376,1.57079774,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",5.5,8.6,5.1955,1.57079833,-1.99995576e-12,1.57079833,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-8.1001,-0.4,4.806,1.57079633,-1.41421312e-06,-3.14159124,1,0.90771,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",3.45,-3.9,4.806,1.57079633,-1.41421312e-06,-3.14159124,1,0.90771,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",10.65,-3.9,4.806,1.57079633,-1.41421312e-06,-3.14159124,1,0.90771,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-0.15,-3.9,4.806,1.57079633,-1.41421312e-06,-3.14159124,1,0.90771,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-2.1,-1.3121,4.8053,1.57079633,0,-1.57079633,1,0.90771,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",7.05,-3.9,4.806,1.57079633,-1.41421312e-06,-3.14159124,1,0.90771,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-5.35,1.8522,4.806,1.57079633,0,-1.57079633,1,0.90771,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-5.35,-1.3121,4.806,1.57079633,0,-1.57079633,1,0.90771,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",7.0051,-0.4,5.3542,1.57079633,-1.41421312e-06,-3.14159124,1.053,0.8711,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",12.25,-7.5164,5.3542,1.57079633,0,-1.57079633,1.026,0.8711,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",12.25,-3.3707,5.3542,1.57079633,0,-1.57079633,1.057,0.8711,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-6.7574,-10.35,5.3542,1.57079633,-1.41421312e-06,-3.14159124,1.06463,0.8711,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",6.9579,-10.35,5.3542,1.57079633,-1.41421312e-06,-3.14159124,1.077,0.8711,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-11.5,1.4556,5.3542,1.57079533,-1.000001e-06,-1.57079733,1.059,0.8711,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.2379,-10.35,5.3542,1.57079633,-1.41421312e-06,-3.14159124,1.026,0.8711,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",3.3641,-10.35,5.3542,1.57079633,-1.41421312e-06,-3.14159124,1.03,0.8711,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-3.5951,-0.4,5.3542,1.57079633,-1.41421312e-06,-3.14159124,1.065,0.8711,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-11.5,-4.9343,5.3387,1.57079633,0,-1.57079633,0.93748,0.8291,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.2454,-0.4,5.3542,1.57777831,1.41914189e-06,3.14159124,1.076,0.8711,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-11.5,-5.9612,5.3384,1.57079533,-1.000001e-06,-1.57079733,0.93748,0.8301,1},
})
addBuilding("betabathhouse_old","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/spa/unique/kutna_hora/betabathhouse_old.cgf",0,0,0.342,0,0,0,1,1,1},
{"objects/manmade/structures/industrial/spa/unique/kutna_hora/betabathhouse_old_int.cgf",0,0,0.342,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a.cgf",-5.5,3.4638,1.394,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-h_100.cgf",-11.4997,1.1291,1.603,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-1.8462,6.5096,1.4541,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-9.1438,5.2,1.4621,1.57079633,-0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-9.144,2.6,1.4621,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-3.375,4.6,1.4541,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-4.9028,7.6527,1.4621,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-d_60.cgf",-8.1264,-0.4001,1.7983,1.57079633,-0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-c_60.cgf",-2.0981,-2.836,1.4921,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-11.4981,-6.9392,2.3227,1.57079633,0,-1.57139633,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-11.5,-3.2102,2.3227,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_100.cgf",-11.5,7.6228,2.3227,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",12.5,-3.0799,1.5691,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",12.5,-8.0639,1.5492,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",5.5,7.5824,2.323,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-d_60.cgf",-3.9494,-0.4,2.3227,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d-dark.cgf",-3.3745,4.8499,4.4995,1.57079633,0,-3.13583963,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d-dark.cgf",-5.35,6.064,4.5083,1.57079633,1.99999961e-06,-1.56991033,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d-dark.cgf",-1.5,6.064,4.5128,1.57079833,-8.85999774e-10,-1.56991033,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d-dark.cgf",-7.9998,4.8499,4.4867,1.57079749,-0.000707107445,-3.14088555,1,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",-11.5,6.6,5.1955,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",-8.375,10.6,5.3376,1.57079633,-0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",5.5,6.6,5.1955,1.57079833,-1.99995576e-12,1.57079833,1,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",5.5,7.6,6.2175,1.57079833,-1.99995576e-12,1.57079833,1,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",-11.5,8.6,5.1955,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",-3.375,10.6,5.3376,1.57079774,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",5.5,8.6,5.1955,1.57079833,-1.99995576e-12,1.57079833,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-8.1001,-0.4,4.806,1.57079633,-1.41421312e-06,-3.14159124,1,0.90771,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",3.45,-3.9,4.806,1.57079633,-1.41421312e-06,-3.14159124,1,0.90771,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",10.65,-3.9,4.806,1.57079633,-1.41421312e-06,-3.14159124,1,0.90771,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-0.15,-3.9,4.806,1.57079633,-1.41421312e-06,-3.14159124,1,0.90771,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-2.1,-1.3121,4.8053,1.57079633,0,-1.57079633,1,0.90771,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",7.05,-3.9,4.806,1.57079633,-1.41421312e-06,-3.14159124,1,0.90771,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-5.35,1.8522,4.806,1.57079633,0,-1.57079633,1,0.90771,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-5.35,-1.3121,4.806,1.57079633,0,-1.57079633,1,0.90771,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.225,-0.4,5.3542,1.57079633,1.41421312e-06,3.14159124,1,0.8711,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",6.975,-10.35,5.3542,1.57079633,-1.41421312e-06,-3.14159124,1,0.8711,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-0.225,-10.35,5.3542,1.57079633,-1.41421312e-06,-3.14159124,1,0.8711,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-11.5,-5.975,5.3542,1.57079533,-1.000001e-06,-1.57079733,1,0.8711,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",12.25,-3.3462,5.3542,1.57079633,0,-1.57079633,1,0.8711,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-11.5,1.4323,5.3542,1.57079533,-1.000001e-06,-1.57079733,1,0.8711,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",3.375,-10.35,5.3542,1.57079633,-1.41421312e-06,-3.14159124,1,0.8711,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-6.725,-10.35,5.3542,1.57079633,-1.41421312e-06,-3.14159124,1,0.8711,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",12.25,-7.5125,5.3542,1.57079633,0,-1.57079633,1,0.8711,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",6.975,-0.4,5.3542,1.57079633,-1.41421312e-06,-3.14159124,1,0.8711,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-3.625,-0.4,5.3542,1.57079633,-1.41421312e-06,-3.14159124,1,0.8711,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-11.5,-4.9344,5.3542,1.57079633,0,-1.57079633,1,0.8711,1},
})
addBuilding("chmelna_02_blacksmith","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/smitheries/unique/chmelna/chmelna_02_blacksmith.cgf",0,0,0,0,0,0,1,1,1},
{"objects/manmade/structures/industrial/mills/wheels/mill_wheel_b_ext.cgf",3.0903,-6.4587,0.8825,0,0,0,1,1,1},
{"objects/manmade/common_fixtures/doors/gate_b_doors.cgf",5.5612,5.7444,0.2811,0,-0,3.14159265,1.03,1.03,1.08},
{"objects/intermediates/elements/window_roof_a.cgf",9.5066,2.8828,9.6411,-1.01229135,0,0,1.21,1.6335,1.21},
{"objects/intermediates/elements/window_roof_a.cgf",11.934,2.9873,9.5475,-1.04719795,0,0,1.21,1.6335,1.21},
{"objects/intermediates/elements/window_roof_a.cgf",11.7624,-2.9087,9.7249,-1.01229183,3.1484021e-08,3.10668653,1.21,1.6335,1.21},
{"objects/intermediates/elements/window_roof_a.cgf",3.7625,2.9268,9.6424,-1.01229135,0,0,1.21,1.6335,1.21},
{"objects/intermediates/elements/window_roof_a.cgf",2.3943,-2.8921,9.715,-1.01201705,-0.0296003277,-3.11977904,1.21,1.6335,1.21},
{"objects/intermediates/elements/window_roof_a.cgf",4.8657,-2.9417,9.7437,-1.01222206,0.0148017091,3.11593611,1.21,1.6335,1.21},
{"objects/intermediates/elements/window_roof_a.cgf",9.3132,-2.8792,9.7121,-1.03001741,-0.0184948337,3.1188387,1.21,1.6335,1.21},
{"objects/intermediates/elements/doorway_townhouse-i_100.cgf",5.5697,6.0332,0.3392,1.56742625,-6.28020262e-07,3.14038067,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-f_60.cgf",-7.3657,-5.971,1.4726,1.55609823,1.08285951e-06,0.00515070147,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",15.0951,-0.0784,9.5911,1.5661922,1.78029775e-07,1.55610416,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-10.1739,6.028,5.7065,1.57079208,3.66000019e-09,-3.13986731,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-14.6136,2.8593,5.6375,1.57353934,2.18236042e-07,-1.57605934,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",15.0951,1.165,6.8896,1.5661922,1.78029775e-07,1.55610416,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-14.6136,-2.2107,5.6375,1.57353934,2.18236042e-07,-1.57605934,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",15.0951,-1.7965,6.8896,1.5661922,1.78029775e-07,1.55610416,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-4.032,6.028,5.7065,1.57079208,3.66000019e-09,-3.13986731,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-2.3902,-5.9752,5.6598,1.5728385,1.71148022e-07,-0.0140178076,1,1,1},
{"objects/manmade/structures/industrial/mills/wheels/mill_wheel_ab_ext_stand.cgf",3.0775,-7.5012,0.4792,0,0,0,1,1.29,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",-14.8346,-1.4049,8.6562,1.57079633,0,-1.57079633,1,1.03947,1},
{"objects/intermediates/elements/window_halftimber_e.cgf",-14.8346,1.3276,8.6562,1.57079633,0,-1.57079633,1,1.03947,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-15.0806,0.7401,11.62,1.57079774,1.57074824,-1.57079774,0.99028,0.70314,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-15.0806,-0.8255,11.62,1.57079774,1.57074824,-1.57079774,0.99028,0.70314,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",9.0084,6.0309,2.6749,1.57078643,-6.46800238e-09,3.14028592,0.84914,1.70113,1},
})
addBuilding("danemark_mill","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/mills/unique/vrchlicko/danemark_mill.cgf",0,0,0.0127,0,0,0,1,1,1},
{"objects/manmade/structures/industrial/mills/wheels/mill_mech.cgf",-2.2219,5.331,0.3301,0,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",3.7635,0.0111,1.5712,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",1.0355,-7.8525,1.5717,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",-3.5004,0.2841,1.5704,1.56790633,8.43879854e-07,1.57138033,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",-3.7688,-4.8597,1.5741,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",1.8107,7.8971,1.5655,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",-1.5993,-7.8525,1.5682,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",-1.1088,7.8971,1.5692,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",-3.4997,5.9469,1.5681,1.57079633,0,1.57079633,1,1,1},
{"objects/manmade/structures/industrial/mills/wheels/flour_box_full.cgf",-1.2678,4.8649,-1.8776,0,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_a.cgf",3.7635,3.491,0.0014,1.57079633,0,1.57079633,1,1,1},
{"objects/manmade/structures/industrial/mills/wheels/mill_wheel_ab_ext_stand.cgf",-5.7924,5.2726,-2.084,0,0,-1.55334329,1,1,1},
{"objects/manmade/structures/industrial/mills/wheels/mill_wheel_a_int.cgf",-2.615,5.3346,-1.6774,0,0,-1.57131959,1,1,1},
})
addBuilding("granary_c","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/granaries/granary_c.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-g.cgf",1.7646,0.0403,3.1885,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",-1.0445,1.5363,3.0856,1.57125751,0.0137729409,0.000841824482,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",-1.0717,-1.2433,3.6017,1.57125195,0.00728443903,0.000843122193,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",-1.0024,1.2853,2.8312,1.57124467,9.59776064e-05,-3.14074976,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",-0.5554,1.2853,3.329,1.57124467,9.59776064e-05,-3.14074976,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",-1.7128,-0.2454,3.4772,1.57124437,9.58109221e-05,-1.56995231,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",1.0541,1.2853,2.8291,1.57124467,9.59776064e-05,-3.14074976,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",-1.9637,-0.6598,2.7041,1.57124437,9.58109221e-05,1.57164035,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",-0.8082,-1.2433,2.823,1.57124467,9.59776064e-05,0.000842893084,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",-1.7128,-0.2252,2.9635,1.57124437,9.58109221e-05,-1.56995231,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",0.619,1.5363,3.0862,1.57125228,0.00806791832,0.000843303209,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",-1.0879,1.5363,3.6065,1.57124467,9.59776064e-05,0.000842893084,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",0.9627,1.2853,3.3356,1.57124467,9.59776064e-05,-3.14074976,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",-0.9804,-1.4959,2.583,1.57124467,9.59776064e-05,-3.14074976,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",0.6655,-1.2421,2.5784,1.57124467,9.59776064e-05,0.000842893084,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",2.0203,0.1011,4.7601,1.57124495,-0.000899189438,-1.56995353,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",-1.9637,-0.5684,3.2102,1.57124437,9.58109221e-05,1.57164035,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",-1.0028,-1.2433,3.0921,1.57124467,9.59776064e-05,0.000842893084,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",0.6397,1.5363,3.6079,1.57124467,9.59776064e-05,0.000842893084,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",2.0311,-0.1621,4.4932,1.57123801,-0.00786720465,-1.56995306,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",-1.7128,-0.2844,2.2188,1.57124437,9.58109221e-05,-1.56995231,1,1,1},
{"objects/special/primitive_cube.cgf",0.0642,1.9697,3.7361,-0.000677660732,-0.45379031,1.57110373,0.16519,2.28746,2.20333},
{"objects/special/primitive_cube.cgf",0.0444,-1.9846,3.7453,-0.000677301237,0.453780034,1.57050933,0.16519,2.28746,2.20333},
})
addBuilding("granary_d","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/granaries/granary_d.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/window_plaster_a-frame_100.cgf",-1.3973,-2.5668,1.4825,1.53275308,1.38705942e-06,-1.44085747e-06,1,1,1},
{"objects/intermediates/elements/window_plaster_a-frame_100.cgf",0.2639,2.5701,1.4805,1.52842758,1.38393851e-06,3.14159121,1,1,1},
{"objects/intermediates/elements/window_plaster_a-frame_100.cgf",1.9389,2.5701,1.4805,1.52842758,1.38393851e-06,3.14159121,1,1,1},
{"objects/intermediates/elements/window_plaster_a-frame_100.cgf",1.6302,-2.5668,1.4825,1.53275308,1.38705942e-06,-1.44085747e-06,1,1,1},
{"objects/intermediates/elements/window_cellar_c.cgf",3.7525,-1.0627,0.6847,1.42363355,-2.31017825e-06,1.57147233,1,1,1},
{"objects/intermediates/elements/window_cellar_c.cgf",-0.4708,-2.693,0.6847,1.42077029,0,0,1,1,1},
{"objects/intermediates/elements/window_cellar_c.cgf",3.5587,0.3413,2.0891,1.51269117,-6.14079999e-05,1.56926847,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-1.6386,1.9349,1.1812,1.57079633,-0,0,1,1,1},
})
addBuilding("granary_e","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/granaries/granary_e.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_blocks_c.cgf",0.1546,2.4824,1.2654,1.57079633,0,-3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-c.cgf",0.2677,2.4404,3.9652,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/window_timber_c.cgf",-2.3354,0.5168,4.3051,-1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_c.cgf",-1.3736,2.4381,4.1764,1.57079633,0,-3.14159265,1,1,1},
})
addBuilding("granary_f","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/granaries/granary_f.cgf",0,0,1.3404,0,0,0,1,1,1},
{"objects/manmade/structures/industrial/hay/hay_feeder_a.cgf",9.3965,-2.8196,1.2238,0,0,-1.55334329,1,1,0.87},
{"objects/manmade/structures/industrial/hay/hay_feeder_a.cgf",9.3462,0.0657,1.2238,0,0,-1.55334329,1,1,0.87},
{"objects/manmade/structures/industrial/hay/hay_stand_bc.cgf",-1.5725,-0.0387,8.5957,0,0,-0.0349077613,0.91,0.91,0.91},
{"objects/intermediates/elements/stairs_350_rustic-a.cgf",-3.6628,0.2621,0.5077,0,0,1.58825077,1,1.1445,1},
{"objects/intermediates/elements/stairs_250_rustic-a.cgf",-3.7139,-0.4658,3.8263,0,0,1.58825077,1,1.21,1},
{"objects/manmade/structures/municipal/compost/compost_big.cgf",7.7565,3.1566,1.2938,0,0,3.07178049,0.728,0.728,0.728},
{"objects/manmade/structures/living/houses/unique/kutna_hora/husova/block_03/pulley_a.cgf",0.7642,0.1932,11.1823,0,0,0.122173942,1,1,1},
{"objects/intermediates/elements/window_townhouse-i_60-beige.cgf",-2.2778,4.4141,4.856,1.57079633,0,0.00131238959,0.86143,0.86143,1},
{"objects/intermediates/elements/window_townhouse-i_60-beige.cgf",-2.2791,-4.3435,4.8621,1.57079633,0,-3.14028026,0.86085,0.86085,1},
{"objects/intermediates/elements/window_townhouse-i_60-beige.cgf",-6.7869,4.4141,4.7384,1.57079633,0,0.00131238959,0.86242,0.86242,1},
{"objects/intermediates/elements/window_townhouse-i_60-beige.cgf",8.1123,4.4141,4.4412,1.57079633,0,0.00131238959,0.86802,0.86802,1},
{"objects/intermediates/elements/window_townhouse-i_60-beige.cgf",6.7121,-4.3435,4.7338,1.57079633,0,-3.14028026,0.86518,0.86518,1},
{"objects/intermediates/elements/window_townhouse-i_60-beige.cgf",-6.7815,-4.3435,4.7427,1.57079633,0,-3.14028026,0.8624,0.8624,1},
{"objects/special/primitive_plane_small.cgf",9.3368,-1.4012,3.404,0.0174290451,-1.22112181,1.41431918e-05,1.6632,6.2727,1},
{"objects/special/primitive_plane_small.cgf",9.6174,1.7451,3.1779,-1.52212922,-1.20388063,-0.0105257539,1.854,0.84568,1},
})
addBuilding("gunsmith","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/smitheries/unique/kutna_hora/gunsmith_b.cgf",0,0,0.0926,0,0,0,1,1,1},
{"objects/manmade/structures/industrial/smitheries/unique/kutna_hora/gunsmith.cgf",0,0,0.0926,0,0,0,1,1,1},
{"objects/manmade/structures/industrial/mills/wheels/mill_wheel_a_ext.cgf",7.7147,15.6412,-0.1934,0,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a.cgf",-4.5401,-8.182,3.6569,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a.cgf",6.6486,5.0159,1.1586,1.57079491,0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a.cgf",-4.5401,-8.182,1.1592,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a.cgf",1.7389,-14.808,1.1203,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a.cgf",-8.8626,-4.8075,1.1586,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_100.cgf",-12.5215,8.6813,8.6583,1.57079033,1.79999904e-11,-1.57079033,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_100.cgf",-12.5215,11.5872,8.6583,1.57079033,1.79999904e-11,-1.57079033,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_100.cgf",12.4857,11.5597,7.6854,1.57079033,1.79999904e-11,1.57080233,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_100.cgf",12.4857,8.6537,7.6854,1.57079033,1.79999904e-11,1.57080233,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_100.cgf",12.4857,10.1509,9.9293,1.57079033,1.79999904e-11,1.57080233,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",4.7183,-14.808,3.8339,1.57079633,0,-0.00356947518,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-12.5122,-9.8577,8.1484,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-10.4142,-14.2049,1.419,1.5708826,-1.26018655e-06,3.13802176,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-3.6475,-5.4049,3.8171,1.57088259,1.53964067e-07,-0.0035694777,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-6.5715,-5.4049,1.4304,1.57088259,1.53964067e-07,-0.0035694777,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-3.3235,-14.2049,3.828,1.5708826,-1.26018655e-06,3.13802176,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",9.8354,-14.808,3.8339,1.57079633,0,-0.00356947518,1,1,1},
{"objects/manmade/structures/industrial/mills/wheels/mill_wheel_ab_ext_stand.cgf",7.727,17.4621,-0.5967,0,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_plaster_b.cgf",-6.6441,-4.8224,3.9357,1.57079633,0,-3.14159265,1,1,1},
{"objects/intermediates/elements/window_plaster_b.cgf",-6.6441,-14.7875,3.9357,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-3.0831,-9.4727,3.7236,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/hole_stone_a.cgf",7.7056,15.0037,-0.1761,1.57079633,0,-3.14154457,1.913,1.913,1.913},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",-0.4601,-9.5927,2.4678,0,-1.57079631,0,1.02064,1.02064,1.02064},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",4.4566,4.5196,4.672,0,1.57079631,0,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",12.2051,4.5243,4.6329,3.10805529,1.5098248,-3.13037248,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",-0.4601,-8.2153,2.5248,0,1.57079631,-0,1.02064,1.02064,1.02064},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",-5.9908,-14.2066,4.8532,0,1.57079633,0,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",-4.5411,-9.5988,2.4663,-1.57079734,9.89669377e-07,-1.59135168,1.0229,1.0229,1.0229},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",12.5276,-2.7138,4.6798,-3.14159265,1.48353001,-3.14159265,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",-0.4641,-12.1341,2.2797,-1.57079833,1.74899917e-08,1.58828655,1.0229,1.0229,1.0229},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",4.4546,-0.9125,4.6662,-0,1.57079631,0,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",5.0502,0.9003,4.6056,1.57079633,0,1.57079633,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",11.6519,2.7148,4.5878,1.57079729,-1.03186557e-06,-1.50600401,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",-2.4973,-14.2066,4.8532,0,1.57079633,0,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",5.0509,4.5257,4.6252,0,1.57079631,0,1.58555,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",-10.8593,-14.2066,4.8532,0,1.57079633,0,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",11.8686,-0.9045,4.5895,3.14159265,-1.57079633,3.14159265,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",-7.3117,-14.2073,2.4458,1.57079633,0,-3.14159265,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",-9.6287,-5.4033,4.8561,0,1.57079633,0,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",-4.5411,-6.8259,2.527,-1.57079734,9.89669377e-07,-1.59135168,1.0229,1.0229,1.0229},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",-5.9898,-5.4023,4.8561,1.57079633,0,0,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",4.455,0.9084,4.6778,1.57079633,0,-1.57079633,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",-4.5411,-12.1693,4.8948,0,-1.55024037,3.14159265,1.0229,1.0229,1.0229},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",11.8868,-4.5383,4.6242,1.57079633,0,-1.57079633,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",-2.4962,-5.4023,4.8561,1.57079633,0,0,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",-2.6562,-14.2066,2.2735,0,1.57079633,0,0.97289,0.97289,0.97289},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",-8.442,-14.2066,4.8532,0,1.57079633,0,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",12.5002,-0.903,4.6658,-0.0102826046,1.5501382,0.0219207289,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",-2.7869,-5.4023,2.4458,1.57079633,0,0,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",-0.4641,-12.1679,4.8943,-1.57079833,1.74899917e-08,1.58828655,1.0229,1.0229,1.0229},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",5.0503,-2.7252,4.5986,0,1.57079631,0,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",-10.0106,-5.4033,2.4307,0,1.57079633,0,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",4.456,-2.7252,4.669,0,1.57079631,0,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",-7.2512,-14.2073,4.8561,1.57079633,0,-3.14159265,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",11.806,0.9123,4.5986,1.57079633,0,-1.49034463,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",5.0506,-0.9125,4.5986,0,1.57079631,0,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",12.3927,0.899,4.6708,1.64629966,-0.0019867969,1.61615657,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",-10.8583,-5.4023,4.8561,1.57079633,0,0,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b.cgf",-8.4407,-5.4023,4.8561,1.57079633,0,0,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",5.0512,2.7049,4.6135,1.57079633,0,1.57079633,1.62274,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",-9.6287,-14.2048,4.8561,1.57079633,0,-3.14159265,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",-7.6047,-5.3912,2.4458,1.60489422,0.000970020817,-0.0284326314,1.64228,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",11.5336,4.5248,4.5833,3.14159265,-1.57079633,3.14159265,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",12.5311,-4.544,4.676,1.65806403,0,1.57079633,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",12.3067,2.6902,4.6465,1.6551453,-0.00373812434,1.62929824,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",5.0513,-4.538,4.6238,1.57079633,0,1.57079633,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",-7.2512,-5.4019,4.8561,1.57079633,0,0,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",11.8845,-2.7152,4.6049,1.57079633,-1.48385141,-1.57079633,1.56627,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",-9.6724,-14.2071,2.4458,1.57079633,0,-3.14159265,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",4.4532,2.7164,4.664,1.57079633,0,-1.57079633,1.56335,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_a.cgf",4.4547,-4.5302,4.6704,1.57079633,0,-1.57079633,1.64171,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_a-half.cgf",-2.5004,-4.8017,4.7386,0,1.57079633,0,1.5031,1.5031,1.5031},
{"objects/intermediates/elements/plaster-a_beam-platform_a-half.cgf",9.3723,-14.813,4.7386,0,1.57079633,0,1.5031,1.5031,1.5031},
{"objects/intermediates/elements/plaster-a_beam-platform_a-half.cgf",11.7648,-14.8063,4.7386,0,1.57079633,0,1.5031,1.5031,1.5031},
{"objects/intermediates/elements/plaster-a_beam-platform_a-half.cgf",-8.4295,-4.8071,4.7386,0,1.57079633,0,1.5031,1.5031,1.5031},
{"objects/intermediates/elements/plaster-a_beam-platform_a-half.cgf",4.6364,-14.8082,4.7386,0,1.57079633,0,1.5031,1.5031,1.5031},
{"objects/intermediates/elements/plaster-a_beam-platform_a-half.cgf",-7.2392,-14.8022,4.7386,0,1.57079633,0,1.5031,1.5031,1.5031},
{"objects/intermediates/elements/plaster-a_beam-platform_a-half.cgf",-9.6287,-4.806,4.7386,0,1.57079633,0,1.5031,1.5031,1.5031},
{"objects/intermediates/elements/plaster-a_beam-platform_a-half.cgf",-5.9807,-4.8066,4.7386,0,1.57079633,0,1.5031,1.5031,1.5031},
{"objects/intermediates/elements/plaster-a_beam-platform_a-half.cgf",-8.4445,-14.8041,4.7386,0,1.57079633,0,1.5031,1.5031,1.5031},
{"objects/intermediates/elements/plaster-a_beam-platform_a-half.cgf",-2.7838,-14.2049,2.4111,0,1.57079633,0,1.5031,1.5031,1.5031},
{"objects/intermediates/elements/plaster-a_beam-platform_a-half.cgf",-10.8609,-14.8045,4.7386,0,1.57079633,0,1.5031,1.5031,1.5031},
{"objects/intermediates/elements/plaster-a_beam-platform_a-half.cgf",-5.9924,-14.8043,4.7386,0,1.57079633,0,1.5031,1.5031,1.5031},
{"objects/intermediates/elements/plaster-a_beam-platform_a-half.cgf",-0.1108,-14.8093,4.7386,0,1.57079633,0,1.5031,1.5031,1.5031},
{"objects/intermediates/elements/plaster-a_beam-platform_a-half.cgf",-7.2363,-4.8043,4.7386,0,1.57079633,0,1.5031,1.5031,1.5031},
{"objects/intermediates/elements/plaster-a_beam-platform_a-half.cgf",-2.5033,-14.8067,4.7386,0,1.57079633,0,1.5031,1.5031,1.5031},
{"objects/intermediates/elements/plaster-a_beam-platform_a-half.cgf",-10.8492,-4.8039,4.7386,0,1.57079633,0,1.5031,1.5031,1.5031},
{"objects/intermediates/elements/plaster-a_beam-platform_b-half.cgf",-9.625,-14.8003,4.7378,1.00010001e-06,1.54248939,-1.57079733,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b-half.cgf",7.0049,-14.8082,4.7386,0,1.57079633,0,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b-half.cgf",-4.8689,-4.8034,4.7386,0,1.57079633,0,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b-half.cgf",2.2575,-4.7823,4.7349,0,1.44000519,1.57079633,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b-half.cgf",-4.5401,-12.1715,2.454,1.41435514e-06,1.54249131,-1.41435514e-06,1.05211,1.05211,1.05211},
{"objects/intermediates/elements/plaster-a_beam-platform_b-half.cgf",-0.1146,-4.8049,4.7386,0,1.57079633,0,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b-half.cgf",-0.4621,-12.1715,2.454,1.41435514e-06,1.54249131,3.14159124,1.05211,1.05211,1.05211},
{"objects/intermediates/elements/plaster-a_beam-platform_b-half.cgf",2.2506,-14.8059,4.7378,1.00010001e-06,1.54248939,-1.57079733,1.5,1.5,1.5},
{"objects/intermediates/elements/plaster-a_beam-platform_b-half.cgf",-4.8707,-14.8041,4.7386,0,1.57079633,0,1.5,1.5,1.5},
})
addBuilding("inn_spa","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/spa/unique/zelejov/inn_spa.cgf",0,0,0,0,0,0,1,1,1},
{"objects/manmade/structures/industrial/spa/unique/zelejov/shed_inn_spa.cgf",0.4659,11.5992,-1.0102,0,0,0,1,1,1},
{"objects/manmade/structures/industrial/spa/unique/zelejov/climbthrough_window_inn_spa_unique.cgf",3.4616,2.0177,3.7884,0,0,0,1,1,1},
{"objects/manmade/structures/industrial/spa/unique/zelejov/sned_inn_spa_base.cgf",0.2842,12.0554,-1.0872,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d.cgf",-3.0406,0.4029,0.7577,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d.cgf",-1.5158,-3.6738,0.7631,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d.cgf",2.4554,2.7785,0.7631,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d.cgf",-2.0578,2.7785,0.7631,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",3.9812,0.9581,1.4785,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",-1.0425,-10.5363,1.5012,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",2.0706,-10.5363,1.5012,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_d-small.cgf",3.7256,6.0424,1.4998,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_d-small.cgf",-3.3229,4.0843,1.5027,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_d-small.cgf",-3.3229,6.0424,1.5027,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_d-small.cgf",3.7232,-8.3445,1.508,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_d-small.cgf",-3.3229,-6.2307,1.5042,1.57079633,0,-1.57079633,1,1,1},
})
addBuilding("malesov_studfarm_barn","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/stables/unique/malesov/malesov_studfarm_barn.cgf",0,0,0.1134,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_stones_a.cgf",-2.6131,-1.6429,1.1222,1.57079633,0,-1.64286191,1,1,1},
{"objects/intermediates/elements/window_stones_small_a.cgf",0.1337,7.8227,1.4375,1.57079633,0,3.0695229,1,1,1},
{"objects/intermediates/elements/window_stones_small_a.cgf",4.0599,3.2626,1.4201,1.57079633,0,1.49718573,1,1,1},
{"objects/intermediates/elements/window_stones_small_a.cgf",-2.2229,3.7628,1.4375,1.57079633,0,-1.64286191,1,1,1},
{"objects/intermediates/elements/window_stones_small_a.cgf",3.7236,-1.298,1.4224,1.57079633,0,1.49718573,1,1,1},
})
addBuilding("nebakov_mill","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/mills/unique/nebakov/nebakov_mill.cgf",0,0,0.1203,0,0,0,1,1,1},
{"objects/manmade/structures/industrial/mills/wheels/mill_mech.cgf",4.2192,0.0454,2.1961,0,0,0.0174542201,1,1,1},
{"objects/manmade/structures/industrial/mills/wheels/mill_mech.cgf",2.4406,-0.3608,2.1961,0,0,0.0174542201,1,1,1},
{"objects/intermediates/elements/stairs_250_rustic-a.cgf",1.4594,0.5986,-0.6849,-0,0,3.14159265,1,1,1},
{"objects/intermediates/elements/stairs_250_rustic-a.cgf",-3.9836,2.2698,-0.1159,0,0,-1.58824937,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a.cgf",-2.7786,-2.6604,1.1203,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a.cgf",-5.6722,6.569,1.1211,1.57079633,0,-1.57079633,1,1,1},
{"objects/manmade/common_fixtures/stairs/stairs_plank_rough_single_a.cgf",-1.85,8.6291,-1.3327,0,0,0.418879459,1,1,1.38},
{"objects/manmade/common_fixtures/stairs/stairs_plank_rough_single_a.cgf",-2.687,7.4775,-1.037,0,0,0.959931621,0.94,0.94,1.2972},
{"objects/manmade/common_fixtures/stairs/stairs_plank_rough_single_b.cgf",-1.5313,8.793,-1.5236,0,0,0.314158453,1,1,1.38},
{"objects/intermediates/elements/niche_shelf-a.cgf",-9.5054,9.2656,0.9608,0,1.57079633,0,1.07569,0.84223,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d_half-white.cgf",-11.3063,2.5726,0.8328,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d_half-white.cgf",-6.6521,1.7917,0.8806,1.57079633,0,-3.14159265,1,1.05911,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d_half-white.cgf",-8.2185,3.3496,0.881,1.57079633,0,-0,1,1.05911,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d_half-white.cgf",-9.6579,1.7797,0.8788,1.57079633,0,3.14159265,1,1.05911,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-d_half-white.cgf",-8.2185,1.7805,0.8933,1.57079633,0,-3.14159265,1,1.05911,1},
{"objects/manmade/structures/industrial/mills/wheels/mill_wheel_ab_ext_stand.cgf",1.9536,-4.9138,0.217,0,0,0,1,1,1},
{"objects/manmade/structures/industrial/mills/wheels/mill_wheel_ab_ext_stand.cgf",4.2565,-4.9517,0.217,0,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",-9.8653,-2.6668,1.2712,1.57257824,-3.78768153e-07,0.00201242711,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",-11.5763,0.5213,1.1768,1.57257833,2.0552404e-07,-1.56878233,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",-11.5763,5.0525,1.2045,1.57257833,2.0552404e-07,-1.56878233,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",-6.7741,-2.6699,1.2689,1.57257824,-3.78768153e-07,0.00201242711,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",-11.5763,7.7073,1.2045,1.57257833,2.0552404e-07,-1.56878233,1,1,1},
{"objects/intermediates/elements/niche_candle-a.cgf",-1.5093,3.5508,1.6052,0,1.57079633,0,1,1,1},
{"objects/manmade/structures/industrial/mills/wheels/mill_wheel_a_int.cgf",4.3083,-0.2253,0.6126,0,0,0,1,1,1},
{"objects/manmade/structures/industrial/mills/wheels/mill_wheel_a_int.cgf",2.0878,-0.6465,0.601,0,0,0,1,1,1},
})
addBuilding("pach_01_mill","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/mills/unique/kutna_hora/pach/pach_01_mill.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-i_60.cgf",5.8569,-5.713,2.0778,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_blocks_a_100.cgf",11.4392,4.7506,3.2192,1.5220619,-3.55219998e-07,1.90519502,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-7.5394,-2.9511,5.0795,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-0.1607,-2.9511,5.0795,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-3.8669,-2.9511,5.0795,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",4.4152,-2.9511,5.0795,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-6.2734,-3.0136,3.1783,1.57084017,-1.24000099e-10,5.6568565e-06,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-2.2644,-3.0136,3.1783,1.57084017,-1.24000099e-10,5.6568565e-06,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",13.3631,-8.5703,1.1423,1.62230908,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",15.9605,0.5926,4.1067,1.53504241,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",5.8548,-3.7366,6.5288,1.5622983,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",8.5305,-8.9267,6.3367,1.53504311,0,-0,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",13.363,-8.4349,3.8829,1.62230908,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",11.5504,-8.9267,6.3367,1.53504311,0,-0,1,1,1},
{"objects/intermediates/elements/window_timber_b.cgf",-2.2746,-2.9511,6.8444,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_b.cgf",7.9183,5.9081,6.8444,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_b.cgf",-6.0846,-2.9511,6.8444,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_b.cgf",1.61,-2.9511,6.8444,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",-11.9802,3.7394,6.6924,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",-11.9802,-0.5409,6.6924,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",-2.8862,5.9,6.6063,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",1.3396,5.9,6.6063,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_a-white.cgf",-7.9317,5.9,6.6063,1.57079633,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-8.0673,6.1206,3.8513,1.54822497,3.717241e-07,3.1388687,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-12.1381,4.0439,3.8513,1.54822483,2.67583941e-07,-1.5735195,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-0.2694,6.1206,3.8513,1.54822497,3.717241e-07,3.1388687,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",1.643,-3.0483,3.8513,1.54822497,3.717241e-07,-0.00272395419,1,1,1},
})
addBuilding("podseminsko_millbarn","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/mills/unique/podseminsko/podseminsko_millbarn.cgf",0,0,0.1038,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_big_timber_f_b.cgf",-3.6857,2.8246,0.1712,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_big_timber_f_b.cgf",-3.6729,-2.864,0.1771,1.57079633,0,0,1,1,1},
{"objects/intermediates/elements/doorway_big_timber_f_b.cgf",0.7787,-0.0159,0.0202,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",7.4466,-1.1775,1.845,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",3.8388,3.079,1.9533,1.5707143,2.66799834e-09,-3.1415276,1,1,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",7.4518,1.4942,1.845,1.57071433,2.70600009e-09,1.57086233,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",-1.4454,-2.6136,1.6524,1.57079633,-0,0,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",-0.2394,-2.6127,1.1326,1.5707242,-0,0,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",3.4215,-2.8648,1.8875,1.5707242,3.57000283e-09,-3.14149366,1.65246,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",5.5152,-2.8675,1.3727,1.5707242,3.57000283e-09,-3.14149366,1.65246,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",2.2164,-2.615,1.1295,1.5707242,5.33460132e-08,0.0014792677,1,1,1},
})
addBuilding("podseminsko_millhouse","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/mills/unique/podseminsko/podseminsko_millhouse.cgf",0,0,1.5656,0,0,0,1,1,1},
{"objects/intermediates/elements/chimney_c.cgf",1.9158,-5.3058,7.0054,0,0,-1.58824937,1.15,1,1},
{"objects/manmade/structures/industrial/mills/unique/podseminsko/podseminsko_mill_backyard.cgf",0,0,1.5656,0,0,0,1,1,1},
{"objects/intermediates/elements/stairs_350_rustic-a.cgf",-4.0886,-3.1212,1.2063,0,0,-1.57079633,1,1,1},
{"objects/manmade/structures/industrial/mills/wheels/mill_mech.cgf",1.7321,3.3976,2.1612,0,0,1.57079633,1,1,1},
{"objects/intermediates/elements/stairs_250_rustic-a.cgf",-1.5044,-3.634,2.023,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_blocks_e.cgf",-3.4884,-1.1697,2.6375,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-1.5382,-4.1231,2.6067,1.5707935,0,3.14159265,1,1,1},
{"objects/intermediates/elements/window_blocks_b.cgf",-1.749,-10.4764,3.0067,1.57079633,0,0,0.63133,0.81418,1},
{"objects/intermediates/elements/window_blocks_b.cgf",-3.4962,-8.4827,3.0067,1.57079633,0,-1.57079633,0.55803,0.81418,1},
{"objects/intermediates/elements/stone_stairs_50_a.cgf",2.2808,-3.751,1.4589,0,0,-1.57079633,1,1.22,1},
{"objects/intermediates/elements/stone_stairs_50_a.cgf",-2.2957,0.6728,0.8836,0,0,-1.57079633,1,1.22,1},
{"objects/intermediates/elements/stone_stairs_50_a.cgf",-2.2924,1.525,0.0805,0,0,-1.57079633,1,1.22,1},
{"objects/intermediates/elements/stone_stairs_50_a.cgf",-2.2903,1.0795,0.4792,0,0,-1.57079633,1,1.22,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",3.5034,-1.7489,3.1452,1.57079633,0,1.57079633,0.84403,1,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",3.5034,5.9569,3.1452,1.57079633,0,1.57079633,0.84403,1,1},
{"objects/manmade/structures/industrial/mills/wheels/flour_box_full.cgf",0.75,3.426,0.0879,0,0,1.57079633,1,1,1},
{"objects/manmade/structures/industrial/mills/wheels/mill_wheel_ab_ext_stand.cgf",6.2095,3.3812,-0.0354,0,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_wooden_b.cgf",-3.4962,3.7837,1.1897,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-1.6188,-4.3729,5.5615,1.57079633,0,-2.82842625e-06,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-3.508,-2.2417,5.5639,1.57079833,1.99995576e-12,-1.57079833,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-1.6141,-10.4842,6.0128,1.57079633,0,-2.82842625e-06,0.72058,0.80095,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-3.2643,-7.877,6.0199,1.57079633,0,1.57079633,0.72058,0.80095,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",1.5554,-10.4842,6.0211,1.57079633,0,-2.82842625e-06,0.69032,0.82653,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",3.5295,-7.9089,6.0255,1.57079633,0,1.57079633,0.70661,0.82653,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",3.5295,-2.4054,6.0255,1.57079633,0,1.57079633,0.70661,0.82653,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-3.4962,0.6379,3.0001,1.57079633,0,-1.57079633,1,1,1},
{"objects/manmade/structures/industrial/mills/wheels/mill_wheel_a_int.cgf",2.0094,3.3613,0.3472,0,0,1.57079633,1,1,1},
})
addBuilding("rabstejnka_mill","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/mills/unique/rabstejnsko/rabstejnka_mill_ext.cgf",0,0,1.8044,0,0,0,1,1,1},
{"objects/manmade/structures/industrial/mills/unique/rabstejnsko/rabstejnka_int.cgf",0,0,1.8044,0,0,0,1,1,1},
{"objects/intermediates/elements/chimney_b.cgf",1.9988,-5.5366,7.2999,0,0,-1.57344374,2.25722,1.34527,1.65299},
{"objects/manmade/structures/industrial/mills/unique/rabstejnsko/rabstejnka_mill_ext_b.cgf",0,0,1.8044,0,0,0,1,1,1},
{"objects/intermediates/elements/stairs_350_rustic-a.cgf",-4.1069,-3.1277,1.4496,0,0,-1.57079633,1,1,1},
{"objects/manmade/structures/industrial/mills/wheels/mill_mech.cgf",1.7627,3.2856,2.3819,0,0,1.58824937,1,1,1},
{"objects/intermediates/elements/stairs_250_rustic-a.cgf",-1.416,-3.6292,2.2805,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_blocks_e.cgf",-3.4962,-1.1307,2.8529,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-1.5382,-4.1231,2.8455,1.5707935,0,3.14159265,1,1,1},
{"objects/intermediates/elements/doorway_blocks_c.cgf",-3.5267,11.2737,1.2233,1.57167922,0.00466769679,-1.57684529,1,1,1.00954},
{"objects/intermediates/elements/doorway_blocks_c.cgf",-3.4927,3.7678,1.5132,1.58554345,0.00466775273,-1.5768451,1,1,1.00954},
{"objects/intermediates/elements/stone_stairs_50_a.cgf",-2.3119,1.0754,0.7869,0,0,-1.57079633,1,1.1718,1},
{"objects/intermediates/elements/stone_stairs_50_a.cgf",2.3306,-3.0643,1.7145,0,0,-1.57079633,1,1.1718,1},
{"objects/intermediates/elements/stone_stairs_50_a.cgf",-2.3119,0.5647,1.1813,0,0,-1.57079633,1,1.1718,1},
{"objects/intermediates/elements/stone_stairs_50_a.cgf",-2.3118,1.6859,0.3128,0,0,-1.57079633,1,1.1718,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",3.5038,9.2521,1.6216,1.57079633,0,1.57079633,0.75666,0.75666,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",3.5038,-1.764,3.4211,1.57079633,0,1.57079633,0.75666,0.75666,1},
{"objects/intermediates/elements/window_townhouse-i_60.cgf",3.5038,5.8571,3.4211,1.57079633,0,1.57079633,0.75666,0.75666,1},
{"objects/manmade/structures/industrial/mills/wheels/mill_wheel_ab_ext_stand.cgf",5.9114,3.4044,0.2704,0,0,1.57079633,1,1,1},
{"objects/manmade/structures/industrial/mills/wheels/flour_box_empty.cgf",0.7096,3.3215,0.3287,0,0,1.58825077,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-1.6188,-4.3729,5.8003,1.57079633,0,-2.82842625e-06,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-1.6189,-4.373,5.8003,1.57079633,0,-2.82842625e-06,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",-3.508,-2.2417,5.8027,1.57079833,1.99995576e-12,-1.57079833,1,1,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-3.2644,-7.8771,6.2587,1.57079633,0,1.57079633,0.72058,0.80095,1},
{"objects/intermediates/elements/window_halftimber_a.cgf",-1.6142,-10.4843,6.2516,1.57079633,0,-2.82842625e-06,0.72058,0.80095,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",3.5295,-7.9089,6.2643,1.57079733,-9.99999e-07,1.57079533,0.70661,0.82653,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",3.5295,-2.4054,6.2643,1.57079733,-9.99999e-07,1.57079533,0.70661,0.82653,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",1.5553,-10.4843,6.2599,1.57079633,0,-2.82842625e-06,0.69032,0.82653,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-1.7719,-10.4828,3.169,1.57013448,-3.83759719e-08,-0.000115965463,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",1.1862,14.6558,1.5655,1.57013448,-3.83759719e-08,3.14147669,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-3.4932,0.6226,3.1997,1.57013433,-3.77339959e-08,-1.57091033,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-3.4932,7.5395,1.7884,1.57013433,-3.77339959e-08,-1.57091033,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-3.4932,-8.4999,3.1997,1.57013433,-3.77339959e-08,-1.57091033,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",1.2894,-10.4828,3.169,1.57013448,-3.83759719e-08,-0.000115965463,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-1.2769,14.6558,1.5655,1.57013448,-3.83759719e-08,3.14147669,1,1,1},
{"objects/manmade/structures/industrial/mills/wheels/mill_wheel_a_int.cgf",2.0312,3.4012,0.6589,0,0,1.58824937,1,1,1},
})
addBuilding("sedlec_monastery_brewery","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/breweries/unique/sedlecko/sedlec_monastery_brewery.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_blocks_b-100.cgf",4.7749,1.1131,8.3996,1.54888787,-0.00162488912,1.60799851,1,1,1},
{"objects/intermediates/elements/doorway_blocks_b-100.cgf",-4.7517,-9.5967,8.4458,1.5143141,-0.00219738706,-1.56323524,1,1.06833,1},
{"objects/intermediates/elements/doorway_townhouse-h_150.cgf",-4.7013,5.8106,8.9762,1.53095173,0.00394779839,-1.55544074,0.91413,1,1},
{"objects/intermediates/elements/doorway_townhouse-h_150.cgf",4.7134,6.2983,8.975,1.54690374,0.00437402114,1.5608893,0.91413,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-4.605,-3.3193,11.6964,1.52115276,-0.00464072889,-1.56347385,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-1.7598,16.3034,9.6956,1.5358924,-0.000305383554,3.136738,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-1.7596,16.197,13.3726,1.54636242,-0.00012705916,3.14022232,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-4.5208,6.5682,13.5011,1.54021707,1.11417655e-06,-1.56692989,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-4.5208,13.3651,13.5011,1.54021707,1.11417655e-06,-1.56692989,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",1.6617,16.1934,13.3726,1.54810616,1.05319987e-08,-3.13772736,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-4.7277,13.3643,9.8235,1.52466317,1.68099869e-07,-1.5669303,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-4.5208,0.0132,13.5011,1.54021707,1.11417655e-06,-1.56692989,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-4.5208,-13.1986,13.5011,1.54021707,1.11417655e-06,-1.56692989,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",4.5066,-6.6393,13.5022,1.54383846,7.45922467e-07,1.56751302,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",-4.5208,-6.6391,13.5011,1.54021707,1.11417655e-06,-1.56692989,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",4.7294,-5.9401,9.2625,1.53249894,1.27133955e-07,1.56751272,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",4.5074,0.013,13.5022,1.54055112,4.68379801e-07,1.57466276,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",4.5095,-13.1988,13.5022,1.54517957,-4.80072101e-07,1.57466265,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_60.cgf",1.6614,16.2785,9.6956,1.54461742,-0.000137142435,3.13241255,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-4.6683,1.2173,10.2121,1.53073152,-8.57808295e-07,-1.55591218,1.14117,1.30185,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",4.6806,12.3008,10.1339,1.53073152,-8.57808295e-07,1.58568047,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",4.5334,12.113,13.4257,1.53073061,3.55544386e-07,1.57236163,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-1.2044,-16.0778,16.1678,1.57079774,1.31199991e-09,-0.0018554484,1.36068,1.36068,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",1.0476,-16.0809,16.1777,1.57079633,0,-0.00744443615,1.36068,1.36068,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",4.4993,6.7848,13.4257,1.5509952,-0.000302688219,1.58567819,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-4.6822,-6.9062,10.2169,1.53073152,-8.57808295e-07,-1.55591218,1.14117,1.30185,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-1.1057,16.1624,16.5742,1.57079633,0,-3.12670933,1.33781,1.33781,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",1.1462,16.1647,16.5643,1.57079633,0,-3.12670933,1.33781,1.33781,1},
})
addBuilding("sedlec_monastery_mill","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/mills/unique/sedlecko/sedlec_monastery_mill.cgf",0,0,0.0999,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_blocks_b-100.cgf",-4.671,6.2713,1.3608,1.53127474,3.71662182e-07,-1.57042326,1,1,1},
{"objects/intermediates/elements/doorway_blocks_b-100.cgf",4.0432,0.2113,1.3759,1.5260375,-5.33750241e-07,1.57466031,1,1,1},
{"objects/intermediates/elements/doorway_townhouse-h_150.cgf",-4.6441,-0.9053,1.8973,1.53366609,4.58879873e-08,-1.56605351,1,1,1},
{"objects/intermediates/elements/window_townhouse-m_100.cgf",-4.5035,-8.3368,4.8097,1.5348924,-5.52763849e-07,-1.57060429,1,0.77828,1},
{"objects/intermediates/elements/window_plaster_c.cgf",3.8686,-8.0314,4.8841,1.54728473,9.29112272e-07,1.57504361,1,1,1},
{"objects/intermediates/elements/window_plaster_c.cgf",3.8558,-3.1102,4.8831,1.54728576,-1.40409992e-07,1.56806214,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-4.5012,3.1447,5.2949,1.53442932,4.01436132e-07,-1.57038927,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",3.901,7.8033,4.599,1.53443022,2.0251991e-07,1.56596752,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-0.3282,-11.4838,7.7683,1.571082,1.91091792e-07,-0.00133784539,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-4.6298,-8.9244,1.6458,1.53792085,4.32399733e-09,-1.57213451,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-0.3373,10.9238,7.9308,1.571082,-5.81759604e-08,-3.14118536,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",1.2966,10.9305,5.7903,1.56235486,2.98901973e-07,-3.14118677,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",4.0103,-7.4082,1.9107,1.53617601,-4.18739792e-07,1.5589865,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-2.0193,10.9323,5.7903,1.55886454,-3.98521643e-07,-3.14118535,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-4.4895,7.4944,5.2946,1.54490061,2.70049815e-07,-1.5703893,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-4.64,3.1447,1.9954,1.53093869,1.11188179e-06,-1.57038927,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",4.0169,7.8034,1.9104,1.53617459,1.02876031e-06,1.57120237,1,1,1},
})
addBuilding("shed_c","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/sheds/shed_c.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",0.0259,1.442,0.1064,1.57079633,0,-3.14159265,1,1,1},
{"objects/intermediates/elements/window_timber_f_big_b.cgf",1.7469,0.072,1.4684,1.57087233,-4.56000071e-10,-1.57078433,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",1.9932,-1.5212,1.7426,1.57071859,0.00294888043,1.56758521,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",-1.6791,-0.2267,1.2268,1.57071859,0.00294888043,1.56758521,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",-1.9324,-1.7333,1.4711,1.57493449,0.00472902475,-1.57369756,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",-0.1477,-3.1152,1.5867,1.57493455,0.00472949489,3.13869197,1,1,1},
})
addBuilding("shed_kh_a","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/sheds/shed_kh_a.cgf",0,0,0.0394,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a.cgf",1.328,4.0577,1.1203,1.57079774,3.56200039e-09,3.13655522,1,1,1},
{"objects/manmade/structures/industrial/sheds/shed_kh_a_gable.cgf",0,0,0.0394,0,0,0,1,1,1},
{"objects/manmade/structures/industrial/sheds/shed_kh_a_gable_climb_through.cgf",0,0,0.0394,0,0,0,1,1,1},
{"objects/intermediates/elements/window_stones_small_a.cgf",5.2905,-0.4167,1.4489,1.57079633,0,3.13642228,1,1,1},
{"objects/intermediates/elements/window_stones_small_a.cgf",-1.2107,4.0701,1.6101,1.57079633,0,3.13642228,1,1,1},
{"objects/intermediates/elements/window_stones_small_a.cgf",5.2934,4.0365,1.6101,1.57079633,0,3.13642228,1,1,1},
})
addBuilding("shed_kh_b","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/sheds/shed_kh_b.cgf",0,0,0.0153,0,0,0,1,1,1},
{"objects/manmade/structures/defensive/gatehouses/unique/nebakov/gate_nebakov.cgf",-0.6977,4.1034,-0.0047,0,0,1.57079633,1,1,1},
{"objects/manmade/structures/industrial/sheds/shed_kh_b_support.cgf",0,0,0.0153,0,0,0,1,1,1},
{"objects/intermediates/elements/window_stones_small_a.cgf",-4.5554,4.9799,1.3883,1.7249138,-1.29536019e-07,-3.05262963,1,1,1},
{"objects/intermediates/elements/window_stones_small_a.cgf",3.1534,4.875,1.4387,1.56616899,-2.50809832e-07,3.13476056,1,1,1},
{"objects/intermediates/elements/window_stones_small_a.cgf",2.3207,0.4735,1.4183,1.5661676,-1.70742131e-07,-3.14044431,1,1,1},
})
addBuilding("shed_kh_c","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/sheds/shed_kh_c.cgf",0,0,2.401,0,0,0,1,1,1},
{"objects/manmade/structures/industrial/sheds/shed_kh_c_gable.cgf",0,0,2.401,0,0,0,1,1,1},
{"objects/intermediates/elements/window_castle_b.cgf",0.0439,4.2085,3.8518,1.61473379,6.42851508e-05,-0.00125188326,0.68544,0.68544,0.61506},
{"objects/intermediates/elements/window_castle_b.cgf",2.8239,4.793,3.8775,1.52685744,-5.60503427e-07,-3.14136065,0.68544,0.68544,0.59663},
{"objects/intermediates/elements/window_castle_b.cgf",-2.5661,4.2038,3.8516,1.61470994,-0.00145854303,0.0334294227,0.68544,0.68544,0.63182},
})
addBuilding("shed_kh_d","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/sheds/shed_kh_d.cgf",0,0,0.0583,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a.cgf",-0.0594,-3.9257,1.1203,1.57079633,0,-1.57166833,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a.cgf",-0.0594,0.0299,1.1203,1.57079633,0,-1.57166833,1,1,1},
{"objects/manmade/structures/living/houses/door_attic_house_1s_4r_b_static.cgf",-0.3484,-0.7901,3.5457,0,-0,-3.05432695,1,1,1},
{"objects/manmade/structures/industrial/sheds/shed_kh_d_gable_planks.cgf",0,0,0.0583,0,0,0,1,1,1},
})
addBuilding("shed_kh_e_b","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/sheds/shed_kh_e_b.cgf",0,0,0.7391,0,0,0,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",2.5929,-2.6866,2.6316,1.57949556,-3.42902546e-05,0.0280420649,1.2,1.2,0.9771},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-3.6553,0.0003,5.6901,1.5785919,-5.74675837e-07,1.59480408,1,1,0.58345},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-2.5214,-2.6866,2.6316,1.57949663,-3.51720061e-05,-0.00199279836,1.2,1.2,0.9771},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",3.9913,0.0003,5.6901,1.5785919,-5.74675837e-07,1.59480408,1,1,0.5604},
})
addBuilding("shed_small_a","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/sheds/shed_small_a.cgf",0,0,0.0415,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_timbered-wall-g.cgf",2.7244,-0.0468,1.1836,1.56775011,-4.47065906e-07,0.000634983251,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",0.1927,1.1613,0.3318,1.57124437,9.58109221e-05,-1.56995231,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",2.5245,2.0284,1.1991,1.57125228,0.00806791832,0.000843303209,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",3.9231,1.1613,0.3318,1.57124437,9.58109221e-05,-1.56995231,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",1.0711,0.2024,0.4579,1.57124467,9.59776064e-05,0.000842893084,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",3.9231,1.1284,1.5918,1.57124437,9.58109221e-05,-1.56995231,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",1.35,1.7775,1.442,1.57124467,9.59776064e-05,-3.14074976,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",0.8338,0.2024,1.7147,1.57125195,0.00728443903,0.000843122193,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",3.6721,0.8788,1.8369,1.57124537,9.68107727e-05,1.57163935,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",-0.0582,0.7859,0.8171,1.57124537,9.68107727e-05,1.57163935,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",0.1927,1.2002,1.5901,1.57124437,9.58109221e-05,-1.56995231,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",1.2747,2.0284,0.4604,1.57124425,-0.00089962885,0.000842670084,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",2.5845,2.0284,0.4559,1.57123849,-0.0078674745,0.000842552378,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",1.0973,0.2024,0.936,1.57124467,9.59776064e-05,0.000842893084,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",0.8176,2.0284,1.7195,1.57124467,9.59776064e-05,0.000842893084,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",0.925,-0.0502,0.696,1.57124467,9.59776064e-05,-3.14074976,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",2.9595,1.7775,0.9421,1.57124467,9.59776064e-05,-3.14074976,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",0.9027,0.2024,1.205,1.57124467,9.59776064e-05,0.000842893084,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",0.861,2.0284,1.1986,1.57125751,0.0137729409,0.000841824482,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",0.1927,1.2205,1.0765,1.57124437,9.58109221e-05,-1.56995231,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",2.8681,1.7775,1.4486,1.57124467,9.59776064e-05,-3.14074976,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",-0.0582,0.8773,1.3231,1.57124537,9.68107727e-05,1.57163935,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",0.9031,1.7775,0.9442,1.57124467,9.59776064e-05,-3.14074976,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",2.5452,2.0284,1.7209,1.57124467,9.59776064e-05,0.000842893084,1,1,1},
{"objects/intermediates/elements/window_timber-g.cgf",3.6721,0.7984,0.5623,1.57124537,9.68107727e-05,1.57163935,1,1,1},
})
addBuilding("smithery_dlc2_d_mirrored","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_d_mirrored_roof.cgf",0,0,0.0264,0,0,0,1,1,1},
{"objects/manmade/structures/industrial/smitheries/unique/dlc2/smithery_dlc2_d_mirrored.cgf",0,0,0.0264,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_plaster_a.cgf",3.0129,-5.2894,1.1448,1.56921524,3.57759537e-07,0.000452547909,1,1,1},
{"objects/intermediates/elements/window_castle_f_100.cgf",0.6068,-5.2778,2.2277,1.55253434,-1.29129928e-07,-1.41415422e-05,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",1.2604,2.5023,1.193,1.57067033,2.10419994e-08,1.57113033,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",2.1705,3.8891,1.193,1.57067046,2.1004016e-08,0.000333754529,1,1,1},
{"objects/intermediates/elements/doorway_plaster_b.cgf",-0.9563,-6.1656,1.1631,1.57067033,2.10419994e-08,1.57113033,1,1,1},
{"objects/intermediates/elements/climbthrough-window_60_a.cgf",5.0853,-0.4117,1.0295,1.57156934,4.17181876e-07,1.5826534,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",0.4538,-8.5965,4.9698,1.56689592,9.30272478e-07,-0.00169847617,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",5.0296,-5.577,4.9698,1.56812431,1.36007192e-06,1.57780235,1,1,1},
{"objects/intermediates/elements/window_townhouse-b_100.cgf",3.2677,-8.5965,4.9698,1.56689592,9.30272478e-07,-0.00169847617,1,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",3.6525,6.3761,5.0879,1.56676732,-2.96129875e-07,1.57313133,1,1,1},
{"objects/intermediates/elements/window_timber_a.cgf",1.3768,9.5797,5.0879,1.56676581,4.62719821e-07,-3.13925778,1,1,1},
{"objects/intermediates/elements/window_plaster_c.cgf",-2.489,9.6946,1.6371,1.49838122,-6.10308127e-07,3.13989592,1,1,1},
{"objects/intermediates/elements/window_plaster_c.cgf",1.1232,9.7036,1.6371,1.49838122,-6.10308127e-07,3.13989592,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-5.0236,-1.5095,2.4101,1.51061723,-6.83620308e-07,-1.56982186,1,1,1},
{"objects/intermediates/elements/window_plaster_b_15x35.cgf",-2.9855,-8.7095,2.5274,1.51061668,-3.70150121e-07,0.000974845756,1,1,1},
})
addBuilding("stable_a","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/stables/stable_a.cgf",0,0,0.1868,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_big_timber_f.cgf",-2.9571,0.1298,0.0169,1.57079675,0.0100270413,-1.57051332,1.20415,1.04551,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",2.9535,2.354,1.8386,-1.57079633,1.99999996e-06,-1.57051433,1,1,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",-0.0697,-3.9814,1.6926,-1.57079633,0,-3.14130981,1,1,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",-0.072,3.981,1.6924,-1.57079633,0,0.000282842623,1,1,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",2.9547,-2.0305,1.8355,-1.57079633,1.99999996e-06,-1.57051433,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",2.9547,-1.7557,1.3138,1.57079633,0,1.57108033,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",2.954,0.8966,0.7726,-1.57079633,0,-1.57051233,1,1,1},
})
addBuilding("stable_i","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/stables/stable_i.cgf",0,0,0.0077,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_f_b.cgf",-10.9058,-0.163,0.0247,1.57079633,0,1.57079633,1,1.10676,1},
{"objects/intermediates/elements/doorway_big_timber_f_b.cgf",-10.9058,-5.2105,0.0247,1.57079633,0,1.57079633,1,1.10676,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",-16.541,-5.018,2.0037,-1.57079742,-0.00927908275,1.57771342,1,1,1},
{"objects/intermediates/elements/window_timber_f_small.cgf",-16.5378,0.0176,1.9878,1.57079544,0.00607801243,-1.56911432,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",-13.0209,-7.7803,1.3113,-1.57079691,-0.0127280508,0.00498097181,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",-15.0009,-7.7764,1.6318,1.57064666,0.0047998513,-3.14149119,1,1,1},
{"objects/intermediates/elements/hole_timber_f_small.cgf",-16.5412,-6.0764,1.4257,1.56767595,0.000291801166,-1.56643777,1,1,1},
})
addBuilding("stable_semin_fortress","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/stables/unique/semin/stable_semin_fortress.cgf",0,0,0.8265,0,0,0,1,1,1},
{"objects/intermediates/elements/window_castle_b.cgf",-36.6816,-22.1986,2.7845,1.57079633,0,0,0.67242,0.7623,0.6327},
{"objects/intermediates/elements/window_castle_b.cgf",-41.9274,-4.6949,2.9126,1.57079633,0,1.57079633,0.62406,0.70747,0.6327},
{"objects/intermediates/elements/window_castle_b.cgf",-42.5598,-9.8328,2.9126,1.57079633,0,-1.57079633,0.60879,0.73713,0.6327},
{"objects/intermediates/elements/window_castle_b.cgf",-42.5653,-19.7728,2.9126,1.57079633,0,-1.57079633,0.67242,0.7623,0.6327},
{"objects/intermediates/elements/window_castle_b.cgf",-41.9274,-14.8954,2.9126,1.57079633,0,1.57079633,0.67339,0.76339,0.6327},
{"objects/intermediates/elements/window_castle_b.cgf",-42.5653,-19.7728,2.9126,1.57079633,0,-1.57079633,0.67242,0.7623,0.6327},
})
addBuilding("stables_nebakov_p1","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/stables/unique/nebakov/stables_nebakov_p1.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",0.6397,7.8034,1.6419,-1.57079626,-0.00761366186,-3.05837132,1.11155,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",4.0495,8.088,1.6185,-1.57079626,-0.00761366186,-3.05837132,1.11155,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",0.6609,2.0438,1.6142,-1.57079626,-0.00761366186,-3.05837132,0.8536,1,1},
{"objects/intermediates/elements/doorway_timber_a2.cgf",-1.3426,1.8681,0.0897,1.56833883,-0.00233891465,0.0871659864,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",2.8789,2.2243,1.8038,-1.56801266,0.00610309415,-3.06469664,1,1,1},
})
addBuilding("tachov_1_smithy","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/smitheries/unique/tachov/tachov_1_smithy.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",2.9986,6.0419,1.55,1.57079433,-7.7399992e-10,1.57002233,1,1,1},
{"objects/intermediates/elements/window_timber_a_big2.cgf",3,4.0096,1.55,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_a2.cgf",2.75,0.2813,0.3126,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_a2.cgf",3,-4.2,0.3337,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/doorway_timber_a2.cgf",-0.7736,-1.0839,0.1533,1.57079633,0,3.14158983,1,1,1},
{"objects/intermediates/elements/doorway_timber_a2.cgf",1.2549,1.6695,0.1582,1.57079633,0,-0,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",-3,0.2813,2.08,1.57079633,0,-1.57079633,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",2.9997,-2.2547,1.56,1.57079633,0,1.57038433,1,1,1},
{"objects/intermediates/elements/window_timber_a_small.cgf",-3,-6.1285,2.08,1.57079633,0,-1.57079633,1,1,1},
})
addBuilding("trader_barn_part","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/barns/unique/troskovice/trader_barn_part.cgf",0,0,0.1479,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_timber_a2.cgf",-3.0055,-2.4258,0.0223,1.57079633,0,-1.57079633,1,1,0.99914},
{"objects/intermediates/elements/doorway_timber_a2.cgf",3.3014,-3.2257,0.135,1.57079633,0,1.57079633,1,1,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",1.7881,4.8389,1.7432,1.57079633,0,3.14158983,0.69432,0.69432,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",3.3014,2.1901,1.4158,1.57079633,0,1.57079633,0.63661,0.63661,1},
{"objects/intermediates/elements/window_halftimber_d.cgf",-3.0022,2.1913,1.5336,1.57079633,0,-1.57079633,0.66513,0.66513,1},
})
addBuilding("workshop_a","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/workshop/workshop_a.cgf",0,0,0.01,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",2.6346,-2.6062,1.0783,1.57079633,0,1.57079633,1,1.01499,1.05019},
{"objects/intermediates/elements/window_halftimber_b.cgf",2.6296,-0.2859,1.5891,1.57079633,0,1.57079633,0.65159,0.82865,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",2.6296,2.3476,1.5891,1.57079633,0,1.57079633,0.64559,0.82865,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",-0.0358,4.7509,1.5463,1.57079633,0,-3.14159265,0.7664,0.77683,1},
})
addBuilding("workshop_b","Complete Workshops TEST",{
{"objects/manmade/structures/industrial/workshop/workshop_b.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/chimney_b.cgf",-1.9188,4.1184,3.6811,-0.057147672,0,1.57079633,1,1,1},
{"objects/manmade/structures/industrial/workshop/workshop_b_attic_doors.cgf",0,0,0,0,0,0,1,1,1},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",2.425,-2.5794,1.3849,1.57079633,0,1.57079633,1,1.01499,1.05019},
{"objects/intermediates/elements/doorway_halftimber_a.cgf",0.1035,-1.3511,1.3849,1.57079633,0,0,1,1.01499,1.05019},
{"objects/intermediates/elements/window_halftimber_b.cgf",-0.2453,4.7778,1.8529,1.57079633,0,-3.14159265,0.7664,0.77683,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",2.4201,2.3745,1.8957,1.57079633,0,1.57079633,0.64559,0.82865,1},
{"objects/intermediates/elements/window_halftimber_b.cgf",2.4201,-0.2591,1.8957,1.57079633,0,1.57079633,0.65159,0.82865,1},
})


-- Read-only ray diagnostic. Coordinates sampled from the test template's openings;
-- approximate envelope, not a proof of wall/floor geometry or player collision flags.
function A:runPhysicsDiag(job,phase)
 local live=System.GetEntity(job.id)
 if not live or live~=job.shell or job.record.ids~=job.ids then
  System.LogAlways('[Architect PhysicsDiag] '..phase..' skipped: shell removed or replaced'); return
 end
 local ca,sa=math.cos(job.yaw),math.sin(job.yaw)
 local function world(x,y,z) return {x=job.pos.x+ca*x-sa*y,y=job.pos.y+sa*x+ca*y,z=job.pos.z+z} end
 local function cast(a,b,mask)
  local hits={}; local d={x=b.x-a.x,y=b.y-a.y,z=b.z-a.z}
  local ok,n=pcall(Physics.RayWorldIntersection,a,d,1,mask,player and player.id or nil,nil,hits)
  if not ok or type(n)~='number' then return 'errors' end
  if n==0 then return 'miss' end
  local h=hits[1]; if not h then return 'errors' end
  local ent=h.entity; local id=type(ent)=='table' and ent.id or ent
  if mask==256 then return 'terrain',h end
  if id==job.id then return 'shell',h end
  for _,part in ipairs(job.ids) do if id==part then return 'assembly',h end end
  return 'other',h
 end
 local function group(label,rays,mask)
  local c={shell=0,assembly=0,other=0,terrain=0,miss=0,errors=0}
  for _,v in ipairs(rays) do
   local kind,h=cast(world(v[1],v[2],v[3]),world(v[4],v[5],v[6]),mask)
   c[kind]=c[kind]+1
   if h then System.LogAlways(string.format('[Architect PhysicsDiag] %s %s %s dist=%s surface=%s',phase,label,kind,tostring(h.dist),tostring(h.surface))) end
  end
  System.LogAlways(string.format('[Architect PhysicsDiag] %s %s shell=%d assembly=%d other=%d terrain=%d miss=%d errors=%d',phase,label,c.shell,c.assembly,c.other,c.terrain,c.miss,c.errors))
 end
 System.LogAlways('[Architect PhysicsDiag] phase='..phase..' shell='..tostring(job.id))
 local roof,floor,ground={},{},{}
 for _,x in ipairs({-2,0,2}) do for _,y in ipairs({-1,2,5}) do
  roof[#roof+1]={x,y,9,x,y,2.5}
  floor[#floor+1]={x,y,0.9,x,y,-0.8}
  ground[#ground+1]={x,y,9,x,y,-5}
 end end
 group('roof_upper',roof,7); group('floor_low',floor,7); group('terrain_only',ground,256)
 local east,west,north,south={},{},{},{}
 for _,h in ipairs({0.7,1.8}) do
  for _,y in ipairs({-1.8,0.5,3.5,5.8}) do
   east[#east+1]={5,y,h,0,y,h}; west[#west+1]={-5,y,h,0,y,h}
  end
  for _,x in ipairs({-2,-0.8,0.8,2}) do
   north[#north+1]={x,8.5,h,x,2,h}; south[#south+1]={x,-4.5,h,x,2,h}
  end
 end
 group('wall_east',east,7); group('wall_west',west,7); group('wall_north',north,7); group('wall_south',south,7)
end
function A:schedulePhysicsDiag(r,shell,pos)
 local job={record=r,ids=r.ids,id=shell.id,shell=shell,pos=pos,yaw=r.a}
 local function run(phase)
  local ok,err=pcall(self.runPhysicsDiag,self,job,phase)
  if not ok then System.LogAlways('[Architect PhysicsDiag] '..phase..' error '..tostring(err)) end
 end
 run('immediate')
 for _,delay in ipairs({1000,3000,6000}) do
  self.physicsDiagSerial=(self.physicsDiagSerial or 0)+1
  local key='PhysicsDiagTimer'..self.physicsDiagSerial
  local phase=tostring(delay)..'ms'
  self[key]=function() self[key]=nil; run(phase) end
  Script.SetTimerForFunction(delay,'Architect.'..key)
 end
end

-- 1.3.3: box-only fallback for the exact test assembly. These envelopes are
-- measured from axis-aligned physics boxes, excluding sloped roof, triangle
-- meshes, and capsules. Uses the same invisible static crate as Mercenaries.
local arch133Boxes={
 {0.08412,6.82848,0.42738,6.05338,0.30000,1.07793}, -- proxy 271
 {2.35573,6.82848,1.80275,1.50845,0.30000,1.69653}, -- proxy 274
 {0.21310,6.82848,1.80275,1.75676,0.30000,1.69653}, -- proxy 277
 {1.34058,6.82848,2.12118,0.53176,0.30000,1.06500}, -- proxy 280
 {3.01232,4.74618,1.31315,0.30000,4.40871,2.53667}, -- proxy 283
 {3.01232,0.95823,1.23495,0.30000,2.15115,2.69307}, -- proxy 286
 {3.01232,-3.61811,1.23495,0.30000,4.87723,2.69307}, -- proxy 289
 {3.01232,-0.64879,2.26704,0.30000,1.08699,0.63501}, -- proxy 292
 {0.07049,-5.87677,1.34415,6.20004,0.27260,2.91112}, -- proxy 295
 {-2.87076,0.54832,1.23495,0.30000,12.88542,2.69307}, -- proxy 298
 {0.00555,0.44223,-0.10348,6.03456,12.60838,0.10480}, -- proxy 310
 {-1.75611,-2.89593,1.41050,2.20017,0.30000,2.94780}, -- proxy 313
 {1.64982,-2.89593,1.41050,2.63780,0.30000,2.94780}, -- proxy 316
 {-0.16132,-2.88936,2.42465,1.09732,0.28001,0.94498}, -- proxy 319
 {0.08252,4.18536,2.74343,5.54740,5.39312,0.32131}, -- proxy 322
 {0.07683,-4.28249,2.87199,4.99884,3.43738,0.30000}, -- proxy 325
 {-2.05392,6.82848,1.80275,1.75676,0.30000,1.69653}, -- proxy 331
 {-0.91880,6.82848,2.12910,0.51716,0.30000,1.04914}, -- proxy 334
 {3.01232,2.28895,2.04611,0.30000,0.52244,1.07687}, -- proxy 337
 {3.01232,2.28895,0.37006,0.30000,0.52244,0.97585}, -- proxy 340
 {0.04754,1.80828,2.62047,5.79250,0.25557,0.24342}, -- proxy 343
}
-- 1.4: locally generated data. Exact tested model remains unchanged.
local arch14Data={
 ["house_1s_2r_a"]={category="Estate Houses",tiles=71,boxes=arch133Boxes},
 -- ARCH14_GENERATED_DATA
}
local function arch133Live(job)
 return job.record.ids==job.ids and System.GetEntity(job.id)==job.shell
end
local function arch133Log(s) System.LogAlways('[Architect 1.4] '..s) end
function A:arch133Fallback(job,reason)
 if not arch133Live(job) or job.fallback then return false end
 job.fallback=true
 local m=mercenaries
 local model=m and m.CampHouseWallCollider
 if type(model)~='string' or not m.SpawnHousePart then arch133Log('fallback unavailable: Mercenaries collider missing'); return false end
 assert(type(job.boxes)=="table" and #job.boxes>0,"no proxy boxes")
 local r=job.record
 local ids=job.ids
 local hidden=r.hidden
 local first=#ids
 local firstHidden=#hidden
 local tmp={}
 local ca,sa=math.cos(job.yaw),math.sin(job.yaw)
 local function world(x,y,z)
  return {x=job.pos.x+ca*x-sa*y,y=job.pos.y+sa*x+ca*y,z=job.pos.z+z}
 end
 local prefix='Architect133Collider_'..self.serial..'_'..math.random(100000,999999)..'_'
 local ok,err=pcall(function()
  -- Use the local bounding box at unit scale to calibrate the crate pivot/size.
  -- No permanent calibration object is left in the world.
  local probe=assert(m:SpawnHousePart(model,job.pos,0,0,0,{x=1,y=1,z=1},prefix..'probe_',tmp))
  local lo,hi=probe:GetLocalBBox()
  assert(lo and hi,'collider bounds missing')
  local dx,dy,dz=hi.x-lo.x,hi.y-lo.y,hi.z-lo.z
  assert(dx>.05 and dy>.05 and dz>.05 and dx<5 and dy<5 and dz<5,'bad collider bounds')
  local cx,cy,cz=(lo.x+hi.x)/2,(lo.y+hi.y)/2,(lo.z+hi.z)/2
  for _,id in ipairs(tmp) do System.RemoveEntity(id) end
  tmp={}
  arch133Log(string.format('fallback %s crate bbox %.3f %.3f %.3f',reason,dx,dy,dz))
  -- Tile long spans: no single very heavily stretched physics object.
  local capX,capY,capZ=math.min(2.8,dx*5),math.min(2.8,dy*5),math.min(2.8,dz*5)
  local need=0
  for _,b in ipairs(job.boxes) do
   need=need+math.ceil(b[4]/capX)*math.ceil(b[5]/capY)*math.ceil(b[6]/capZ)
  end
  assert(need<=200,'collider budget exceeded '..need)
  local total=#ids
  for _,rec in ipairs(self.records) do
   if rec~=r then total=total+(rec.ids and #rec.ids or 1) end
  end
  assert(total+need<=1200,'scene collider budget exceeded')
  for _,b in ipairs(job.boxes) do
   local nx,ny,nz=math.ceil(b[4]/capX),math.ceil(b[5]/capY),math.ceil(b[6]/capZ)
   local wx,wy,wz=b[4]/nx,b[5]/ny,b[6]/nz
   -- 6 mm seam overlap so narrow gaps between tiles aren't introduced.
   local sx,sy,sz=(wx+.006)/dx,(wy+.006)/dy,(wz+.006)/dz
   for ix=1,nx do for iy=1,ny do for iz=1,nz do
    local x=b[1]-b[4]/2+(ix-.5)*wx
    local y=b[2]-b[5]/2+(iy-.5)*wy
    local z=b[3]-b[6]/2+(iz-.5)*wz
    local pos=world(x-cx*sx,y-cy*sy,z-cz*sz)
    local e=assert(m:SpawnHousePart(model,pos,0,0,job.yaw,{x=sx,y=sy,z=sz},prefix,ids),'collider spawn failed')
    hidden[#hidden+1]=e.id
    e:DrawSlot(0,self.show and 1 or 0)
    pcall(function() e:RenderShadow(false) end)
    pcall(function() e:SetViewDistRatio(1) end)
   end end end
  end
  arch133Log('fallback complete id='..tostring(job.id)..' colliders='..(#ids-first))
  self:msg('House collision fallback | '..(#ids-first)..' colliders')
 end)
 for _,id in ipairs(tmp) do pcall(System.RemoveEntity,id) end
 if not ok then
  for j=#ids,first+1,-1 do pcall(System.RemoveEntity,ids[j]); ids[j]=nil end
  for j=#hidden,firstHidden+1,-1 do hidden[j]=nil end
  arch133Log('fallback rolled back: '..tostring(err))
  self:msg('House collision fallback failed; see log')
  return false
 end
 return true
end
local oldAssemble12=A.assemble
function A:assemble(r,c)
 if c[6]~='building12' then return oldAssemble12(self,r,c) end
 local parts=self.buildingParts[r.i]
 local ids={}; r.ids=ids; r.hidden={}
 local ca,sa=math.cos(r.a),math.sin(r.a)
 local prefix='ArchitectBuilding_'..self.serial..'_'..math.random(100000,999999)..'_'
 local shell,shellPos
 local ok,err=pcall(function()
  for j,v in ipairs(parts) do
   local pos={x=r.x+ca*v[2]-sa*v[3],y=r.y+sa*v[2]+ca*v[3],z=r.z+v[4]}
   local scale={x=v[8],y=v[9],z=v[10]}
   local e=mercenaries:SpawnHousePart(v[1],pos,v[5],v[6],v[7]+r.a,scale,prefix..j..'_',ids)
   assert(e and e.id,'missing part '..j..' '..v[1])
   if j==1 then shell=e; shellPos=pos end
  end
 end)
 if not ok then self:remove(r); self:msg('Building rollback: '..tostring(err)); return false end
 local data=arch14Data[c[1]]
 if data then
  local v=parts[1]
  -- Geometry is measured in the shell's local coordinates; preserve the
  -- prefab's original yaw and offset when the player rotates the assembly.
  if not (shell and math.abs(v[5])<0.0001 and math.abs(v[6])<0.0001
    and math.abs(v[8]-1)<0.0001 and math.abs(v[9]-1)<0.0001 and math.abs(v[10]-1)<0.0001) then
   self:remove(r); self:msg('Unsupported shell transform'); return false
  end
  local job={record=r,ids=ids,id=shell.id,shell=shell,pos=shellPos,yaw=r.a+v[7],boxes=data.boxes}
  local good,placed=pcall(self.arch133Fallback,self,job,c[1])
  if not good or not placed then
   self:remove(r); arch133Log('building rolled back '..c[1]..' '..tostring(placed))
   self:msg('Building collision failed; nothing placed'); return false
  end
  self:msg('Estate | '..c[1]..' | '..#r.hidden..' colliders')
 else
  self:msg('Building TEST '..c[1]..' | '..#ids..' mesh parts')
 end
 return true
end
local oldBatch12=A.batch
function A:batch(rows)
 local total=0
 for _,list in ipairs({self.records,rows}) do
  for _,r in ipairs(list) do
   local c=self.catalog[r.i]
   local p=self.buildingParts[r.i]
   total=total+(r.ids and #r.ids or (p and (#p+(arch14Data[c[1]] and arch14Data[c[1]].tiles or 0)) or (hut(c) and 130 or ((c[6]=='wall' or c[6]=='short') and 18 or ((c[6]=='well' or c[6]=='fence') and 11 or (c[6]=='bed' and 2 or 1))))))
  end
 end
 if total>1200 then self:msg('Building entity budget reached'); return false end
 return oldBatch12(self,rows)
end
local oldLine12=A.lineToggle
function A:lineToggle()
 if self.buildingParts[self.index] then self:msg('Buildings: single placement only'); return end
 return oldLine12(self)
end
local oldSelect12=A.select
function A:select(n)
 local result=oldSelect12(self,n)
 if self.buildingParts[self.index] and self.line then
  self.line=false; self.anchor=nil
  if self.spec then self:refresh() end
 end
 return result
end
-- Curate the tested and locally qualified buildings without changing IDs.
local estateHouses,estateUtility=0,0
local defaultEstate
for i,c in ipairs(A.catalog) do
 local d=arch14Data[c[1]]
 if c[6]=='building12' and d then
  c[4]=d.category
  if d.category=='Estate Houses' then estateHouses=estateHouses+1
  else estateUtility=estateUtility+1 end
  if c[1]=='house_1s_2r_a' then defaultEstate=i end
  arch133Log('catalog #'..i..' '..c[1]..' boxes='..#d.boxes..' estimated='..d.tiles)
 end
end
-- Put the personal base categories first. Names and catalogue IDs stay intact.
local order,used={"Estate Houses"},{["Estate Houses"]=true}
if estateUtility>0 then order[#order+1]="Estate Utility"; used["Estate Utility"]=true end
for _,name in ipairs({"Homestead","Fences","Wells","Interior","Furniture","Yard","Trees","Garden","Farm","Paths"}) do
 for _,existing in ipairs(A.categories) do
  if existing==name and not used[name] then order[#order+1]=name; used[name]=true; break end
 end
end
for _,name in ipairs(A.categories) do if not used[name] then order[#order+1]=name; used[name]=true end end
A.categories=order
for k in pairs(totals) do totals[k]=nil end
for _,c in ipairs(A.catalog) do totals[c[4]]=(totals[c[4]] or 0)+1; c.ordinal=totals[c[4]] end
if defaultEstate then A.index=defaultEstate; A.cat=1 end
local estateStatus=A.status
function A:status()
 local c=self.catalog[self.index]
 local d=c and c[6]=='building12' and arch14Data[c[1]]
 if d then return estateStatus(self)..(c[1]=='house_1s_2r_a' and ' | BOX OK' or ' | BOX TEST') end
 return estateStatus(self)
end
System.LogAlways('[Architect] 1.4 Estate loaded: '..estateHouses..' houses, '..estateUtility..' utility; stable input bridge retained')
