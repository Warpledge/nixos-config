// ============================================================
// Omni pack: AE2 storage at LV, autocrafting at MV
// ============================================================
// GTNH 2.9.2 gates AE2 at EV (titanium plus EV hulls, and the
// inscriber presses from an EV laser engraver). This moves the
// storage network to LV and the crafting blocks to MV. Recipes
// are mirrored from the coremod's ScriptAppliedEnergistics2 and
// GT5U's recipe loaders (GT 5.09.54.277), materials swapped.
// Tracked in the nixos-config repo:
// docs/personal/gaming/minecraft_servers/GTNH/2.9.2-omni/
// "Could not find recipe to remove!" in minetweaker.log means
// an id below is wrong: check it with /mt hand.
// ============================================================

// ------------------------------------------------------------
// Machine-recipe removals (run before the LV/MV re-adds)
// ------------------------------------------------------------

// Inscriber presses: calculation, engineering, logic, silicon (EV)
mods.gregtech.RecipeRemover.remove("gt.recipe.laserengraver",
    [<ore:blockIron>.firstItem, <ore:craftingLensBlue>.firstItem], []);
mods.gregtech.RecipeRemover.remove("gt.recipe.laserengraver",
    [<ore:blockIron>.firstItem, <ore:craftingLensYellow>.firstItem], []);
mods.gregtech.RecipeRemover.remove("gt.recipe.laserengraver",
    [<ore:blockIron>.firstItem, <ore:craftingLensCyan>.firstItem], []);
mods.gregtech.RecipeRemover.remove("gt.recipe.laserengraver",
    [<ore:blockIron>.firstItem, <ore:craftingLensWhite>.firstItem], []);

// Item Circuit Tier I (HV forming press) and Item Processor Tier I
// (HV assembler), both inside the 1k storage component
mods.gregtech.RecipeRemover.remove("gt.recipe.press",
    [<dreamcraft:EngravedGoldChip>, <BuildCraft|Silicon:redstoneChipset:2>], []);
mods.gregtech.RecipeRemover.remove("gt.recipe.assembler",
    [<appliedenergistics2:item.ItemMultiMaterial:22>, <dreamcraft:GoldCoreChip>], []);

// ME glass cable (MV), co-processor 1x (HV), 1k crafting storage (EV)
mods.gregtech.RecipeRemover.remove("gt.recipe.assembler",
    [<appliedenergistics2:item.ItemMultiPart:140> * 3,
     <appliedenergistics2:item.ItemMultiMaterial:8> * 2], []);
mods.gregtech.RecipeRemover.remove("gt.recipe.assembler",
    [<appliedenergistics2:tile.BlockCraftingUnit>,
     <appliedenergistics2:item.ItemMultiMaterial:24> * 2], []);
mods.gregtech.RecipeRemover.remove("gt.recipe.assembler",
    [<appliedenergistics2:item.ItemMultiMaterial:35>,
     <appliedenergistics2:tile.BlockCraftingUnit>], []);

// ------------------------------------------------------------
// LV: processors and the parts inside storage
// ------------------------------------------------------------

// Presses: same iron block and lens, 100 s at 30 EU/t. "* 0" keeps the lens;
// the ore entry adds one recipe per lens of that colour. Lens gems without
// planets: sapphire (blue), green sapphire (cyan), yellow garnet (yellow) as
// Twilight Forest small ores; diamond or glass (white).
mods.gregtech.PrecisionLaser.addRecipe(<appliedenergistics2:item.ItemMultiMaterial:13>,
    <ore:blockIron>.firstItem, <ore:craftingLensBlue> * 0, 2000, 30);
mods.gregtech.PrecisionLaser.addRecipe(<appliedenergistics2:item.ItemMultiMaterial:14>,
    <ore:blockIron>.firstItem, <ore:craftingLensYellow> * 0, 2000, 30);
mods.gregtech.PrecisionLaser.addRecipe(<appliedenergistics2:item.ItemMultiMaterial:15>,
    <ore:blockIron>.firstItem, <ore:craftingLensCyan> * 0, 2000, 30);
mods.gregtech.PrecisionLaser.addRecipe(<appliedenergistics2:item.ItemMultiMaterial:19>,
    <ore:blockIron>.firstItem, <ore:craftingLensWhite> * 0, 2000, 30);

// Printed silicon from plain silicon; the stock recipe wants solar-grade
mods.gregtech.FormingPress.addRecipe(<appliedenergistics2:item.ItemMultiMaterial:20>,
    <ore:plateSilicon>.firstItem, <appliedenergistics2:item.ItemMultiMaterial:19> * 0, 200, 16);

// Engraved gold chip: diamond lens instead of nether star or dilithium
mods.gregtech.PrecisionLaser.addRecipe(<dreamcraft:EngravedGoldChip>,
    <ore:plateGold>.firstItem, <ore:lensDiamond>.firstItem * 0, 100, 30);
mods.gregtech.FormingPress.addRecipe(<dreamcraft:GoldCoreChip>,
    <dreamcraft:EngravedGoldChip>, <BuildCraft|Silicon:redstoneChipset:2>, 300, 30);
mods.gregtech.Assembler.addRecipe(<dreamcraft:LogicProcessorItemGoldCore>,
    <appliedenergistics2:item.ItemMultiMaterial:22>, <dreamcraft:GoldCoreChip>, 100, 30);

// ME glass cable
mods.gregtech.Assembler.addRecipe(<appliedenergistics2:item.ItemMultiPart:16> * 3,
    <appliedenergistics2:item.ItemMultiPart:140> * 3,
    <appliedenergistics2:item.ItemMultiMaterial:8> * 2, 100, 30);

// ------------------------------------------------------------
// LV: storage blocks (titanium/stainless to steel, EV/HV parts to LV)
// ------------------------------------------------------------

recipes.removeShaped(<appliedenergistics2:tile.BlockController>);
recipes.addShaped(<appliedenergistics2:tile.BlockController>, [
    [<ore:plateSteel>, <ore:circuitBasic>, <ore:plateSteel>],
    [<appliedenergistics2:item.ItemMultiMaterial:24>, <appliedenergistics2:tile.BlockFluix>,
     <appliedenergistics2:item.ItemMultiMaterial:24>],
    [<ore:plateSteel>, <ore:circuitBasic>, <ore:plateSteel>]]);

recipes.removeShaped(<appliedenergistics2:tile.BlockEnergyCell>);
recipes.addShaped(<appliedenergistics2:tile.BlockEnergyCell>, [
    [<ore:plateCertusQuartz>, <appliedenergistics2:item.ItemMultiMaterial:8>, <ore:plateCertusQuartz>],
    [<ore:circuitBasic>, <appliedenergistics2:tile.BlockFluix>, <ore:circuitBasic>],
    [<ore:plateCertusQuartz>, <ore:cableGt08Tin>, <ore:plateCertusQuartz>]]);

recipes.removeShaped(<appliedenergistics2:tile.BlockChest>);
recipes.addShaped(<appliedenergistics2:tile.BlockChest>, [
    [<ore:plateSteel>, <ore:circuitBasic>, <ore:plateSteel>],
    [<appliedenergistics2:item.ItemMultiPart:16>, <IronChest:BlockIronChest:4>,
     <appliedenergistics2:item.ItemMultiPart:16>],
    [<ore:plateSteel>, <ore:circuitBasic>, <ore:plateSteel>]]);

recipes.removeShaped(<appliedenergistics2:tile.BlockDrive>);
recipes.addShaped(<appliedenergistics2:tile.BlockDrive>, [
    [<ore:plateSteel>, <appliedenergistics2:item.ItemMultiMaterial:24>, <ore:plateSteel>],
    [<appliedenergistics2:item.ItemMultiPart:16>, <appliedenergistics2:tile.BlockChest>,
     <appliedenergistics2:item.ItemMultiPart:16>],
    [<ore:plateSteel>, <ore:circuitBasic>, <ore:plateSteel>]]);

recipes.removeShaped(<appliedenergistics2:tile.BlockCharger>);
recipes.addShaped(<appliedenergistics2:tile.BlockCharger>, [
    [<ore:plateSteel>, <appliedenergistics2:item.ItemMultiMaterial:7>, <ore:plateSteel>],
    [<ore:cableGt01Copper>, <gregtech:gt.blockmachines:371>, <ore:cableGt01Copper>],
    [<ore:plateSteel>, <appliedenergistics2:item.ItemMultiMaterial:7>, <ore:plateSteel>]]);

recipes.removeShaped(<appliedenergistics2:tile.BlockInscriber>);
recipes.addShaped(<appliedenergistics2:tile.BlockInscriber>, [
    [<ore:plateSteel>, <ore:gemFluix>, <ore:plateSteel>],
    [<IC2:itemRecipePart>, <gregtech:gt.blockmachines:601>, <IC2:itemRecipePart>],
    [<ore:plateSteel>, <ore:gemFluix>, <ore:plateSteel>]]);

recipes.removeShaped(<appliedenergistics2:tile.BlockCellWorkbench>);
recipes.addShaped(<appliedenergistics2:tile.BlockCellWorkbench>, [
    [<ore:craftingToolScrewdriver>, <gregtech:gt.metaitem.01:32740>, <ore:craftingToolWrench>],
    [<ore:screwSteel>, <minecraft:crafting_table>, <ore:screwSteel>],
    [<ore:plateSteel>, <appliedenergistics2:item.ItemMultiMaterial:23>, <ore:plateSteel>]]);

recipes.removeShaped(<appliedenergistics2:tile.BlockIOPort>);
recipes.addShaped(<appliedenergistics2:tile.BlockIOPort>, [
    [<appliedenergistics2:item.ItemMultiPart:16>, <ore:plateSteel>,
     <appliedenergistics2:item.ItemMultiPart:16>],
    [<appliedenergistics2:tile.BlockDrive>, <appliedenergistics2:item.ItemMultiPart:16>,
     <appliedenergistics2:tile.BlockDrive>],
    [<ore:plateSteel>, <appliedenergistics2:item.ItemMultiMaterial:22>, <ore:plateSteel>]]);

// 1k cell, crafted directly; the housing + component route is unchanged
recipes.removeShaped(<appliedenergistics2:item.ItemBasicStorageCell.1k>);
recipes.addShapedMirrored(<appliedenergistics2:item.ItemBasicStorageCell.1k>, [
    [<ore:craftingToolHardHammer>, <ore:plateCertusQuartz>, <ore:screwCertusQuartz>],
    [<ore:plateSteel>, <appliedenergistics2:item.ItemMultiMaterial:35>, <ore:plateSteel>],
    [<ore:screwCertusQuartz>, <ore:plateSteel>, <ore:craftingToolScrewdriver>]]);

// ME terminal: MV circuit to LV
recipes.removeShaped(<appliedenergistics2:item.ItemMultiPart:380>);
recipes.addShapedMirrored(<appliedenergistics2:item.ItemMultiPart:380>, [
    [<ore:stickNetherQuartz>, <ore:screwQuartzite>, <ore:stickNetherQuartz>],
    [<appliedenergistics2:item.ItemMultiPart:180>, <ore:circuitBasic>, <ore:plateCertusQuartz>],
    [<ore:stickNetherQuartz>, <ore:craftingToolScrewdriver>, <ore:stickNetherQuartz>]]);

// ------------------------------------------------------------
// MV: autocrafting (titanium to aluminium, EV parts to MV)
// ------------------------------------------------------------

recipes.removeShaped(<appliedenergistics2:tile.BlockCraftingUnit>);
recipes.addShaped(<appliedenergistics2:tile.BlockCraftingUnit>, [
    [<ore:plateAluminium>, <appliedenergistics2:item.ItemMultiMaterial:22>, <ore:plateAluminium>],
    [<ore:circuitBasic>, <appliedenergistics2:item.ItemMultiMaterial:24>, <ore:circuitBasic>],
    [<ore:plateAluminium>, <appliedenergistics2:item.ItemMultiMaterial:23>, <ore:plateAluminium>]]);

recipes.removeShaped(<appliedenergistics2:tile.BlockMolecularAssembler>);
recipes.addShaped(<appliedenergistics2:tile.BlockMolecularAssembler>, [
    [<ore:plateAluminium>, <ore:blockGlass>, <ore:plateAluminium>],
    [<appliedenergistics2:item.ItemMultiMaterial:44>, <gregtech:gt.blockmachines:212>,
     <appliedenergistics2:item.ItemMultiMaterial:43>],
    [<ore:plateAluminium>, <ore:blockGlass>, <ore:plateAluminium>]]);

// Shaped only: the part-to-block shapeless conversion stays
recipes.removeShaped(<appliedenergistics2:tile.BlockInterface>);
recipes.addShaped(<appliedenergistics2:tile.BlockInterface>, [
    [<ore:plateAluminium>, <appliedenergistics2:item.ItemMultiPart:16>, <ore:plateAluminium>],
    [<appliedenergistics2:item.ItemMultiMaterial:44>, <gregtech:gt.blockcasings:2>,
     <appliedenergistics2:item.ItemMultiMaterial:43>],
    [<ore:plateAluminium>, <appliedenergistics2:item.ItemMultiPart:16>, <ore:plateAluminium>]]);

// Co-processor 1x and 1k crafting storage in an MV assembler
mods.gregtech.Assembler.addRecipe(<appliedenergistics2:tile.BlockCraftingUnit:1>,
    <appliedenergistics2:tile.BlockCraftingUnit>,
    <appliedenergistics2:item.ItemMultiMaterial:24> * 2, 100, 120);
mods.gregtech.Assembler.addRecipe(<appliedenergistics2:tile.BlockCraftingStorage>,
    <appliedenergistics2:item.ItemMultiMaterial:35>,
    <appliedenergistics2:tile.BlockCraftingUnit>, 400, 120);
