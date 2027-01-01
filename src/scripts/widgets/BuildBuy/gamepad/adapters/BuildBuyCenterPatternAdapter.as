package widgets.BuildBuy.gamepad.adapters
{
   import olympus.input.InputAction;
   import olympus.input.InputTrigger;
   import olympus.localization.KeysConsole;
   import widgets.BuildBuy.gamepad.BuildBuyActionCodes;
   
   public class BuildBuyCenterPatternAdapter extends BuildBuyCenterAdapterBase
   {
      
      public function BuildBuyCenterPatternAdapter()
      {
         super();
         SetMouseButtonActions(MOUSEACTION_DOWN,MOUSEACTION_UP);
      }
      
      override protected function InitializeInputs() : void
      {
         super.InitializeInputs();
         SetUseFaceButtonForRotation(true);
         AddUndoRedoActions();
         AddObjectRotateActions();
         SetConfirmActionLegend(KeysConsole.BUILDBUY_PLACE);
         GetFirstInputAction(BuildBuyActionCodes.ALT_ROTATE_OBJECT).SetLegendKey(KeysConsole.BUILDBUY_ROTATE_FLOOR_PATTERN);
         var _loc1_:InputAction = InputAction.WhenTriggered(InputTrigger.FromActionCode(BuildBuyActionCodes.TOGGLE_TILE_SIZE)).CallGameService("BBToggleQuarterTile").SetLegendKey(KeysConsole.BUILDBUY_TOGGLE_TILE_SIZE);
         AddInputAction(_loc1_);
      }
   }
}

