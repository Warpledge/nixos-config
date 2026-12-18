// ============================================================
// Omni pack: AE2 assembler twins at LV and HV
// ============================================================
// Companion to omni_ae2_early.zs, kept apart so a mistake here
// can't stop the main script.
// ============================================================

// ------------------------------------------------------------
// Assembler twins of the tool-free shaped recipes
// ------------------------------------------------------------
// GT adds an assembler copy (circuit 2) of most tool-free shaped
// recipes at load, which keeps the old materials. Remove those and
// add LV/HV copies of the shaped recipes in omni_ae2_early.zs. An
// ore-dict input expands into one recipe per matching item. GT's
// builder rejects a null fluid, so each copy takes 72 mB of tin.
// No copy matched for the molecular assembler, charger or
// inscriber on 2026-12-11; check NEI for a leftover EV one.

val nc2 = <gregtech:gt.integrated_circuit:2>;
val tin = <liquid:molten.tin> * 72;
val ti = <ore:plateTitanium>.firstItem;
val hv = <ore:circuitAdvanced>.firstItem;
val cable = <appliedenergistics2:item.ItemMultiPart:16>;

mods.gregtech.RecipeRemover.remove("gt.recipe.assembler", [ti, hv,
    <appliedenergistics2:item.ItemMultiMaterial:24>, <appliedenergistics2:tile.BlockFluix>, nc2], []);
mods.gregtech.RecipeRemover.remove("gt.recipe.assembler", [<ore:plateCertusQuartz>.firstItem,
    <appliedenergistics2:item.ItemMultiMaterial:8>, hv, <appliedenergistics2:tile.BlockFluix>,
    <ore:cableGt08Aluminium>.firstItem, nc2], []);
mods.gregtech.RecipeRemover.remove("gt.recipe.assembler", [<ore:plateStainlessSteel>.firstItem,
    <ore:circuitGood>.firstItem, cable, <IronChest:BlockIronChest:4>, nc2], []);
mods.gregtech.RecipeRemover.remove("gt.recipe.assembler", [ti,
    <appliedenergistics2:item.ItemMultiMaterial:24>, cable, <appliedenergistics2:tile.BlockChest>, hv, nc2], []);
mods.gregtech.RecipeRemover.remove("gt.recipe.assembler", [ti,
    <appliedenergistics2:item.ItemMultiMaterial:22>, <ore:circuitBasic>.firstItem,
    <appliedenergistics2:item.ItemMultiMaterial:24>, <appliedenergistics2:item.ItemMultiMaterial:23>, nc2], []);
mods.gregtech.RecipeRemover.remove("gt.recipe.assembler", [ti, cable,
    <appliedenergistics2:item.ItemMultiMaterial:44>, <gregtech:gt.blockcasings:4>,
    <appliedenergistics2:item.ItemMultiMaterial:43>, nc2], []);
mods.gregtech.RecipeRemover.remove("gt.recipe.assembler", [cable, ti,
    <appliedenergistics2:tile.BlockDrive>, <appliedenergistics2:item.ItemMultiMaterial:22>, nc2], []);

// LV storage
mods.gregtech.Assembler.addRecipe(<appliedenergistics2:tile.BlockController>,
    [<ore:plateSteel> * 4, <ore:circuitBasic> * 2, <appliedenergistics2:item.ItemMultiMaterial:24> * 2,
     <appliedenergistics2:tile.BlockFluix>, nc2 * 0], tin, 50, 30);
mods.gregtech.Assembler.addRecipe(<appliedenergistics2:tile.BlockEnergyCell>,
    [<ore:plateCertusQuartz> * 4, <appliedenergistics2:item.ItemMultiMaterial:8>, <ore:circuitBasic> * 2,
     <appliedenergistics2:tile.BlockFluix>, <ore:cableGt08Tin>, nc2 * 0], tin, 50, 30);
mods.gregtech.Assembler.addRecipe(<appliedenergistics2:tile.BlockChest>,
    [<ore:plateSteel> * 4, <ore:circuitBasic> * 2, cable * 2, <IronChest:BlockIronChest:4>, nc2 * 0],
    tin, 50, 30);
mods.gregtech.Assembler.addRecipe(<appliedenergistics2:tile.BlockDrive>,
    [<ore:plateSteel> * 4, <appliedenergistics2:item.ItemMultiMaterial:24>, cable * 2,
     <appliedenergistics2:tile.BlockChest>, <ore:circuitBasic>, nc2 * 0], tin, 50, 30);
mods.gregtech.Assembler.addRecipe(<appliedenergistics2:tile.BlockCharger>,
    [<ore:plateSteel> * 4, <appliedenergistics2:item.ItemMultiMaterial:7> * 2, <ore:cableGt01Copper> * 2,
     <gregtech:gt.blockmachines:371>, nc2 * 0], tin, 50, 30);
mods.gregtech.Assembler.addRecipe(<appliedenergistics2:tile.BlockIOPort>,
    [cable * 3, <ore:plateSteel> * 3, <appliedenergistics2:tile.BlockDrive> * 2,
     <appliedenergistics2:item.ItemMultiMaterial:22>, nc2 * 0], tin, 50, 30);
mods.gregtech.Assembler.addRecipe(<appliedenergistics2:tile.BlockInscriber>,
    [<ore:plateSteel> * 4, <ore:gemFluix> * 2, <IC2:itemRecipePart> * 2,
     <gregtech:gt.blockmachines:601>, nc2 * 0], tin, 50, 30);

// HV crafting
mods.gregtech.Assembler.addRecipe(<appliedenergistics2:tile.BlockCraftingUnit>,
    [<ore:plateStainlessSteel> * 4, <appliedenergistics2:item.ItemMultiMaterial:22>,
     <ore:circuitAdvanced> * 2, <appliedenergistics2:item.ItemMultiMaterial:24>,
     <appliedenergistics2:item.ItemMultiMaterial:23>, nc2 * 0], tin, 50, 480);
mods.gregtech.Assembler.addRecipe(<appliedenergistics2:tile.BlockMolecularAssembler>,
    [<ore:plateStainlessSteel> * 4, <minecraft:glass> * 2,
     <appliedenergistics2:item.ItemMultiMaterial:44>, <gregtech:gt.blockmachines:213>,
     <appliedenergistics2:item.ItemMultiMaterial:43>, nc2 * 0], tin, 50, 480);
mods.gregtech.Assembler.addRecipe(<appliedenergistics2:tile.BlockInterface>,
    [<ore:plateStainlessSteel> * 4, cable * 2, <appliedenergistics2:item.ItemMultiMaterial:44>,
     <gregtech:gt.blockcasings:3>, <appliedenergistics2:item.ItemMultiMaterial:43>, nc2 * 0],
    tin, 50, 480);
