package widgets.BuildBuy.gamepad.adapters
{
   import gamedata.BuildBuy.Context.ContextData;
   import gamedata.BuildBuy.constants.CatalogResourceTypes;
   import gamedata.BuildBuy.constants.FilterCategories;
   import gamedata.BuildBuy.shared.CatalogProduct;
   import gamedata.BuildBuy.shared.ProductFilter;
   import olympus.gamepad.EnterParams;
   import olympus.gamepad.NavManager;
   import olympus.input.IInputFocusable;
   import olympus.input.InputAction;
   import olympus.input.InputTrigger;
   import olympus.io.CommunicationManager;
   import olympus.localization.KeysConsole;
   import olympus.localization.LocKey;
   import olympus.utils.ArrayUtils;
   import olympus.utils.TuningTagsUtils;
   import widgets.BuildBuy.constants.ActionModes;
   import widgets.BuildBuy.gamepad.BuildBuyActionCodes;
   
   public class BuildBuyCenterMainAdapter extends BuildBuyCenterAdapterBase
   {
      
      protected var bEyedropperActive:Boolean = false;
      
      protected var bRedesignActive:Boolean = false;
      
      protected var mbBlockContextMenuActive:Boolean;
      
      protected var mEyedropperOrSellDownAction:InputAction;
      
      protected var mRoofIsSelected:Boolean = false;
      
      protected var mRedesignOrIndependantEavesDownAction:InputAction;
      
      public function BuildBuyCenterMainAdapter()
      {
         super();
      }
      
      override protected function InitializeInputs() : void
      {
         super.InitializeInputs();
         AddUndoRedoActions();
         this.mEyedropperOrSellDownAction = InputAction.WhenTriggered(InputTrigger.FromActionCode(BuildBuyActionCodes.EYEDROPPER_OR_DELETE_ROOM,true)).CallFunction(this.OnSellRoomOrUseEyedropperButtonDown).SetValidCheck(this.CanSellRoomOrUseEyedropper).SetLegendKey(KeysConsole.SELECTIONMODE_EYEDROPPER_TOOL);
         var _loc1_:InputAction = InputAction.WhenTriggered(InputTrigger.FromActionCode(BuildBuyActionCodes.EYEDROPPER_OR_DELETE_ROOM,false)).CallFunction(this.OnEyedropperButtonUp);
         this.mRedesignOrIndependantEavesDownAction = InputAction.WhenTriggered(InputTrigger.FromActionCode(BuildBuyActionCodes.REDESIGN,true)).CallFunction(this.OnRedesignButtonDown).SetLegendKey(KeysConsole.SELECTIONMODE_DESIGN_TOOL);
         var _loc2_:InputAction = InputAction.WhenTriggered(InputTrigger.FromActionCode(BuildBuyActionCodes.REDESIGN,false)).CallFunction(this.OnRedesignButtonUp);
         AddInputActions([this.mEyedropperOrSellDownAction,_loc1_,this.mRedesignOrIndependantEavesDownAction,_loc2_]);
      }
      
      protected function OnSellRoomOrUseEyedropperButtonDown() : void
      {
         if(this.mbBlockContextMenuActive)
         {
            CommunicationManager.CallGameService("BBDeleteSelectedObject");
         }
         else
         {
            this.bEyedropperActive = true;
            CommunicationManager.SendUIMessage("BBToggleEyedropper",true);
            FireMouseMoveEvent();
         }
      }
      
      protected function CanSellRoomOrUseEyedropper() : Boolean
      {
         if(this.mbBlockContextMenuActive)
         {
            return CommunicationManager.CallGameService("BBCanDeleteSelectedObject") as Boolean;
         }
         return true;
      }
      
      protected function OnEyedropperButtonUp() : void
      {
         if(this.bEyedropperActive)
         {
            this.bEyedropperActive = false;
            CommunicationManager.CallGameService("BBUseEyedropperTool");
         }
      }
      
      protected function OnRedesignButtonDown() : void
      {
         if(this.mRoofIsSelected)
         {
            CommunicationManager.CallGameService("BBSetIndependentEaves",true,true);
         }
         else
         {
            this.bRedesignActive = true;
            CommunicationManager.SendUIMessage("BBToggleDesignTool",true);
            FireMouseMoveEvent();
         }
      }
      
      protected function OnRedesignButtonUp() : void
      {
         if(this.mRoofIsSelected)
         {
            CommunicationManager.CallGameService("BBSetIndependentEaves",false,true);
         }
         else if(this.bRedesignActive)
         {
            this.bRedesignActive = false;
            CommunicationManager.CallGameService("BBUseDesignTool");
         }
      }
      
      protected function OnObjectSelected(param1:Object) : void
      {
         var _loc2_:ProductFilter = null;
         var _loc3_:CatalogProduct = null;
         var _loc4_:Boolean = false;
         var _loc5_:BuildBuyCenterObjectSelectedAdapter = null;
         this.mRoofIsSelected = false;
         this.mRedesignOrIndependantEavesDownAction.SetLegendKey(KeysConsole.SELECTIONMODE_DESIGN_TOOL);
         if(param1)
         {
            if(param1.filter)
            {
               _loc2_ = new ProductFilter(param1.filter);
               NavManager.Instance.FocusPan(GetAdapterForProduct(_loc2_,false));
            }
            else
            {
               _loc3_ = new CatalogProduct(param1);
               _loc4_ = false;
               if(_loc3_)
               {
                  _loc4_ = _loc3_.IsInventoryable() && _loc3_.resourceKey.type == CatalogResourceTypes.OBJECT && !ArrayUtils.ContainsAny(TuningTagsUtils.GetGroup(FilterCategories.BUILDGROUP_ALL),param1["productTags"]);
               }
               _loc5_ = new BuildBuyCenterObjectSelectedAdapter(_loc4_);
               _loc5_.mbShouldSwitchBackToMainAdapterWhenObjectDeselected = true;
               NavManager.Instance.FocusForward(_loc5_);
            }
         }
      }
      
      protected function OnShowContextUI(param1:Object) : void
      {
         var _loc2_:ContextData = param1 as ContextData || new ContextData(param1);
         switch(_loc2_.contextType)
         {
            case ContextData.CONTEXT_ROOF:
               this.mRoofIsSelected = _loc2_.id != -1;
               this.mRedesignOrIndependantEavesDownAction.SetLegendKey(this.mRoofIsSelected ? KeysConsole.BUILDBUY_INDEPENDENT_EAVES : KeysConsole.SELECTIONMODE_DESIGN_TOOL);
               break;
            case ContextData.CONTEXT_BLOCK:
            case ContextData.CONTEXT_STAIRS:
            case ContextData.CONTEXT_MULTI_BLOCK:
            case ContextData.CONTEXT_FOUNTAIN:
            case ContextData.CONTEXT_YARD:
            case ContextData.CONTEXT_POOL:
               break;
            default:
               return;
         }
         this.SetBlockContextMenuActive(_loc2_.id != -1);
      }
      
      protected function SetBlockContextMenuActive(param1:Boolean) : void
      {
         if(this.mbBlockContextMenuActive == param1)
         {
            return;
         }
         this.mbBlockContextMenuActive = param1;
         if(param1)
         {
            this.mEyedropperOrSellDownAction.SetLegendKey(KeysConsole.BUILDBUY_INVENTORY_SELL);
         }
         else
         {
            this.mEyedropperOrSellDownAction.SetLegendKey(KeysConsole.SELECTIONMODE_EYEDROPPER_TOOL);
         }
      }
      
      override protected function OnEntered(param1:EnterParams = null) : IInputFocusable
      {
         AddMessageListener("BBShowProductInfo",this.OnObjectSelected);
         AddMessageListener("BBProductCloned",this.OnObjectSelected);
         AddMessageListener("BBShowContext",this.OnShowContextUI);
         var _loc2_:IInputFocusable = super.OnEntered(param1);
         var _loc3_:int = CommunicationManager.CallUIService("BBGetActionMode") as int;
         if(_loc3_ == ActionModes.CATALOG_SELECT)
         {
            CommunicationManager.CallGameService("BBCancelUserTool",null,true);
         }
         return _loc2_;
      }
      
      override public function Exit() : void
      {
         super.Exit();
         RemoveMessageListener("BBShowProductInfo",this.OnObjectSelected);
         RemoveMessageListener("BBProductCloned",this.OnObjectSelected);
         RemoveMessageListener("BBShowContext",this.OnShowContextUI);
         CommunicationManager.SendUIMessage("BBHideProductToolTip");
         BuildBuyGameStateAdapter.ResetTriggers();
         if(this.bEyedropperActive)
         {
            this.bEyedropperActive = false;
            CommunicationManager.SendUIMessage("BBToggleEyedropper",false);
         }
         if(this.bRedesignActive)
         {
            this.bRedesignActive = false;
            CommunicationManager.SendUIMessage("BBToggleDesignTool",false);
         }
      }
   }
}

