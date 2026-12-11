// ============================================================
// Omni pack: AE2 storage cells, 4k at LV and 16k at MV
// ============================================================
// Companion to omni_ae2_early.zs (which does the 1k). 64k and up
// stay at HV. Stock 2.9.2 builds every cell from stainless and
// aluminium plates; the 4k and 16k components need a cleanroom,
// and the 16k one an EV processor (Item Processor Tier II).
// Mirrored from the coremod's ScriptAppliedEnergistics2,
// ScriptCoreMod and CircuitAssemblerRecipes at 2.9.106.
// ============================================================

val nc2 = <gregtech:gt.integrated_circuit:2>;
val solder = <liquid:molten.tin> * 144;

// ------------------------------------------------------------
// Cells crafted directly (the housing + component route is unchanged)
// ------------------------------------------------------------

recipes.removeShaped(<appliedenergistics2:item.ItemBasicStorageCell.4k>);
recipes.addShapedMirrored(<appliedenergistics2:item.ItemBasicStorageCell.4k>, [
    [<ore:craftingToolHardHammer>, <ore:plateCertusQuartz>, <ore:screwCertusQuartz>],
    [<ore:plateSteel>, <appliedenergistics2:item.ItemMultiMaterial:36>, <ore:plateSteel>],
    [<ore:screwCertusQuartz>, <ore:plateSteel>, <ore:craftingToolScrewdriver>]]);

recipes.removeShaped(<appliedenergistics2:item.ItemBasicStorageCell.16k>);
recipes.addShapedMirrored(<appliedenergistics2:item.ItemBasicStorageCell.16k>, [
    [<ore:craftingToolHardHammer>, <ore:plateCertusQuartz>, <ore:screwCertusQuartz>],
    [<ore:plateAluminium>, <appliedenergistics2:item.ItemMultiMaterial:37>, <ore:plateAluminium>],
    [<ore:screwCertusQuartz>, <ore:plateAluminium>, <ore:craftingToolScrewdriver>]]);

// ------------------------------------------------------------
// Components: no cleanroom, programmed circuit 2 so they don't
// clash with the stock cleanroom recipes (circuit 1)
// ------------------------------------------------------------

// 4k: LV circuit assembler
mods.gregtech.CircuitAssembler.addRecipe(<appliedenergistics2:item.ItemMultiMaterial:36>,
    [<ore:circuitBasic> * 4, <ore:circuitPrimitive> * 16, <dreamcraft:LogicProcessorItemGoldCore>,
     <gregtech:gt.metaitem.03:32100>, nc2 * 0], solder, 200, 30);

// 16k: MV circuit assembler
mods.gregtech.CircuitAssembler.addRecipe(<appliedenergistics2:item.ItemMultiMaterial:37>,
    [<ore:circuitGood> * 4, <ore:circuitBasic> * 16, <dreamcraft:EngineeringProcessorItemDiamondCore>,
     <gregtech:gt.metaitem.03:32101>, nc2 * 0], solder, 200, 120);

// ------------------------------------------------------------
// Item Processor Tier II (inside the 16k component) to MV
// ------------------------------------------------------------
// Stock: engraved diamond chip in an EV laser engraver, diamond
// core chip in an HV forming press, processor in an EV assembler.

mods.gregtech.RecipeRemover.remove("gt.recipe.laserengraver",
    [<ore:lensDiamond>.firstItem, <ore:plateDiamond>.firstItem], []);
mods.gregtech.RecipeRemover.remove("gt.recipe.press",
    [<dreamcraft:EngravedDiamondCrystalChip>, <BuildCraft|Silicon:redstoneChipset:3>], []);
mods.gregtech.RecipeRemover.remove("gt.recipe.assembler",
    [<appliedenergistics2:item.ItemMultiMaterial:24>, <dreamcraft:DiamondCoreChip>], []);

mods.gregtech.PrecisionLaser.addRecipe(<dreamcraft:EngravedDiamondCrystalChip>,
    <ore:plateDiamond>.firstItem * 4, <ore:lensDiamond>.firstItem * 0, 400, 120);
mods.gregtech.FormingPress.addRecipe(<dreamcraft:DiamondCoreChip>,
    <dreamcraft:EngravedDiamondCrystalChip>, <BuildCraft|Silicon:redstoneChipset:3>, 300, 120);
mods.gregtech.Assembler.addRecipe(<dreamcraft:EngineeringProcessorItemDiamondCore>,
    <appliedenergistics2:item.ItemMultiMaterial:24>, <dreamcraft:DiamondCoreChip>, 100, 120);
