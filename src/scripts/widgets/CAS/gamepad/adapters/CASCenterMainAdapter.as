package widgets.CAS.gamepad.adapters
{
   import gamedata.CAS.shared.CASConfiguration;
   import olympus.gamepad.EnterParams;
   import olympus.input.IInputFocusable;
   import olympus.input.InputAction;
   import olympus.input.InputTrigger;
   import olympus.input.adapters.VirtualCursorInputAdapter;
   import olympus.io.CommunicationManager;
   import olympus.localization.KeysConsole;
   import widgets.CAS.gamepad.CASActionCodes;
   
   public class CASCenterMainAdapter extends VirtualCursorInputAdapter
   {
      
      protected var mbFocusBodyOnBack:Boolean = false;
      
      public function CASCenterMainAdapter()
      {
         super();
      }
      
      override protected function InitializeInputs() : void
      {
         super.InitializeInputs();
         SetMouseButtonActions(MOUSEACTION_DOWN,MOUSEACTION_UP);
         CenterVirtualCursor();
         EnableTicker();
         OnBackCall(this.OnBack);
         var _loc1_:InputAction = InputAction.WhenTriggered(InputTrigger.FromActionCode(CASActionCodes.OPEN_CONTEXT_MENU)).DispatchUIMessage("CASOpenContextMenuFromZoomState").SetLegendKey(KeysConsole.CAS_DISPLAY_OPTIONS);
         var _loc2_:InputAction = InputAction.WhenTriggered(InputTrigger.FromActionCode(CASActionCodes.MODIFY_BODY)).SetLegendKey(KeysConsole.CAS_MODIFY_BODY).SetValidCheck(this.ShouldShowModifyBody);
         var _loc3_:InputAction = InputAction.WhenTriggered(InputTrigger.FromActionCode(CASActionCodes.OPEN_VARIATIONS_FOR_PART)).SetLegendKey(KeysConsole.CAS_DESIGN_OPTIONS);
         SetConfirmActionLegend(null);
         AddInputActions([_loc1_,_loc2_,_loc3_]);
      }
      
      override protected function OnEntered(param1:EnterParams = null) : IInputFocusable
      {
         return super.OnEntered(param1);
      }
      
      override protected function OnExited() : void
      {
         super.OnExited();
         CommunicationManager.SendUIMessage("CASHideCursorAttachment");
      }
      
      protected function OnBack() : void
      {
         if(this.mbFocusBodyOnBack)
         {
            CommunicationManager.CallGameService("CasSetCameraModeBody");
         }
      }
      
      public function SetFocusBodyOnBack(param1:Boolean) : void
      {
         this.mbFocusBodyOnBack = param1;
      }
      
      protected function ShouldShowModifyBody() : Boolean
      {
         return !CASConfiguration.IsConfigured(CASConfiguration.SHOW_CAREER_LOOKS_ONLY);
      }
   }
}

