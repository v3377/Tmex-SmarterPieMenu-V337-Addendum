package widgets.Gameplay.PieMenu
{
   import flash.events.FocusEvent;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.geom.Point;
   import flash.ui.Keyboard;
   import flash.utils.Dictionary;
   import flash.utils.Timer;
   import gamedata.Exchange.ExchangeData;
   import gamedata.Gameplay.InteractionMenu.InteractionCategory;
   import gamedata.Gameplay.InteractionMenu.InteractionMenuData;
   import gamedata.Gameplay.InteractionMenu.InteractionMenuItem;
   import gamedata.Gameplay.Persistence.GameSaveLockUnlock;
   import gamedata.Gameplay.PieMenu.PieMenuButtonData;
   import gamedata.Gameplay.shared.GameplayStateData;
   import gamedata.Gameplay.shared.WorldPickResult;
   import gamedata.TutorialTip.TutorialMode;
   import gamedata.shared.*;
   import olympus.constants.DialogTypes;
   import olympus.constants.GameStateFlags;
   import olympus.constants.InputActionPriorities;
   import olympus.constants.KeyCodes;
   import olympus.constants.VirtualCursorConstants;
   import olympus.core.Ticker;
   import olympus.core.UISettings;
   import olympus.core.widget.WidgetBase;
   import olympus.events.PushButtonEvent;
   import olympus.events.TickerEvent;
   import olympus.extensions.TooltipExtension;
   import olympus.gamepad.EnterParams;
   import olympus.gamepad.LayoutAPI;
   import olympus.gamepad.NavDirection;
   import olympus.gamepad.NavManager;
   import olympus.gui.buttons.Button;
   import olympus.input.IInputFocusable;
   import olympus.input.InputAction;
   import olympus.input.InputTrigger;
   import olympus.input.adapters.DynamicOmnidirectionalAdapter;
   import olympus.io.CommunicationManager;
   import olympus.io.DebugCommands;
   import olympus.io.InputActionManager;
   import olympus.localization.Keys;
   import olympus.localization.KeysGE;
   import olympus.localization.KeysGP;
   import olympus.localization.LocKey;
   import olympus.objects.SimPB;
   import olympus.utils.DisplayObjectUtils;
   import olympus.utils.InputUtils;
   import olympus.utils.MovieClipUtils;
   import olympus.utils.SystemUtils;
   import scaleform.clik.controls.TextInput;
   import scaleform.clik.managers.FocusHandler;
   import scaleform.gfx.MouseEventEx;
   import widgets.Gameplay.PieMenu.constants.PieMenuConstants;
   import widgets.Gameplay.PieMenu.constants.PieMenuTunables;
   import widgets.Gameplay.events.*;
   import widgets.Gameplay.gamepad.adapters.GameplayCenterDragAdapter;
   
   [SWF(width="400",height="400",backgroundColor="#666666",frameRate="30")]
   public class PieMenuMain extends WidgetBase
   {
      
      public var mcMenu:PieMenuBase;
      
      protected var mPickResults:WorldPickResult = new WorldPickResult();
      
      protected var mLastInteractionRequestId:uint;
      
      protected var mMenuData:InteractionMenuData;
      
      protected var isCloseEvent:Boolean;
      
      protected var isInventoryRequest:Boolean;
      
      protected var itemPosition:Point;
      
      public var btnTravel:Button;
      
      protected var mRoot:InteractionCategory;
      
      protected var mInputActionExit:InputAction;
      
      protected var mInputActionHideTravelBtn:InputAction;
      
      protected var mbSocialMenuDisabled:Boolean;
      
      protected var mbForceDisableTravelBtn:Boolean = false;
      
      protected var mbShiftOnPickup:Boolean = false;
      
      internal var mInputAdapter:DynamicOmnidirectionalAdapter;
      
      public var lastPieMessage:InteractionMenuData;
      
      public var searchString:String;
      
      protected var lastPickResults:WorldPickResult;
      
      protected var tmLastInteractionRequestId:uint;
      
      public var mcInput:TextInput;
      
      public var lastItems:Array;
      
      public var mSubmitTimer:Timer;
      
      public var categoryMap:Dictionary;
      
      protected var mInputActionTrigger:InputAction;
      
      public var searchFontSize:String;
      
      public var searchMode:int;
      
      public var pendingSearchActivation:Boolean = 0;
      
      public function PieMenuMain()
      {
         super();
         mbShouldAddToControllerSimulatedStack = true;
      }
      
      override public function Initialize() : void
      {
         super.Initialize();
         this.mcInput.focusable = false;
         Telemetry.EnableVisibilityTelemetry = false;
         with(this.mcMenu)
         {
            visible = false;
            addEventListener(PieMenuEvent.OPTION_SELECTED,OnOptionSelected,false,0,true);
            addEventListener(PieMenuEvent.MENU_CANCELLED,OnMenuCancelled,false,0,true);
            AddMessageListener("OpenPieMenuWithObjectId",OnOpenPieMenu);
         }
         this.refreshTimeout.addEventListener(TimerEvent.TIMER_COMPLETE,this.RefreshExpired,false,0,true);
         this.reopenTimer.addEventListener(TimerEvent.TIMER_COMPLETE,this.RequestFreshMenu,false,0,true);
         this.mcMenu.btnSettings.addEventListener(PushButtonEvent.CLICK,this.OnSettingsButtonClick,false,0,true);
         AddMessageListener("PieMenuCreate",this.HandlePieMenuCreate,InteractionMenuData);
         AddMessageListener("SimActivated",this.HandleSimChanged);
         AddMessageListener("SimDeactivated",this.HandleSimChanged);
         AddMessageListener("WorldPickDownEvent",this.HandleWorldPickDown);
         AddMessageListener("WorldPickUpEvent",this.HandleWorldPickUp);
         AddMessageListener("GameplayOptionsChanged",this.HandleOptionsValueChanged);
         AddMessageListener("ForceDisableTravelBtn",this.HandleForceDisableTravelBtn);
         AddMessageListener("SituationStart",this.HandleSituationStart);
         AddMessageListener("SituationEnded",this.HandleSituationEnd);
         AddMessageListener("TMFocusPieSearch",this.TMFocusPieSearch);
         CommunicationManager.RegisterServiceHandler("ToggleTravelButton",this.HandleToggleTravelButton,this);
         DebugCommands.Register("ui.qa.close_interaction_menu",this.DebugCommandCloseInteractionMenu,"","Closes the interaction menu.");
         this.btnTravel.visible = false;
         this.btnTravel.addEventListener(PushButtonEvent.CLICK,this.OnTravelButtonClicked,false,0,true);
         MovieClipUtils.DisableMouseScrollOnClip(this);
         this.mbSocialMenuDisabled = CommunicationManager.CallGameService("OptionsGetValue",{"name":"TradSocialMenuEnabled"});
         this.mInputActionExit = InputAction.WhenTriggered(InputTrigger.FromKeyBinding(Keyboard.ESCAPE)).CallFunction(this.HandleEscapeKey).SetPriority(InputActionPriorities.ESC_PIE_MENU);
         this.mInputActionHideTravelBtn = InputAction.WhenTriggered(InputTrigger.FromKeyBinding(Keyboard.ESCAPE)).CallFunction(this.HandleHideTravelBtn).SetPriority(InputActionPriorities.ESC_PIE_MENU);
         if(SystemUtils.UsingConsoleInputMode)
         {
            this.InitGamepad();
         }
         this.lastItems = new Array();
         this.mcInput.textField.addEventListener(KeyboardEvent.KEY_UP,this.OnKeyPress,false,0,true);
         this.mcInput.textField.addEventListener(KeyboardEvent.KEY_DOWN,this.OnKeySpam,false,0,true);
         this.mSubmitTimer = new Timer(260,1);
         this.mSubmitTimer.addEventListener(TimerEvent.TIMER_COMPLETE,this.OnSubmitTimerComplete,false,0,true);
         this.LoadTriggerMode();
         this.LoadFontSize();
      }
      
      override public function Unload() : void
      {
         this.StopPendingRefresh();
         if(this.mcMenu.visible)
         {
            CommunicationManager.SendMessage("HidePieMenu",null);
         }
         super.Unload();
         Ticker.Remove(this.btnTravel);
         InputActionManager.UnregisterAction(this.mInputActionExit);
         InputActionManager.UnregisterAction(this.mInputActionHideTravelBtn);
         InputActionManager.UnregisterAction(this.mInputActionTrigger);
         DebugCommands.Unregister("ui.qa.close_interaction_menu");
         DebugCommands.Unregister("ui.toggle_pie_menu_visualizer");
         DebugCommands.Unregister("ui.debug_social_front_page");
         CommunicationManager.RemoveMessageListener("PieMenuCreate",this.HandlePieMenuCreate,this);
         stage.removeEventListener(FocusEvent.MOUSE_FOCUS_CHANGE,this.OnFocusChange);
         stage.removeEventListener(MouseEvent.CLICK,this.OnStageMouseClick);
         stage.removeEventListener(MouseEvent.MOUSE_DOWN,this.OnMouseDownOnStage);
         stage.removeEventListener(FocusEvent.MOUSE_FOCUS_CHANGE,this.OnTravelBtnFocusChange);
         stage.removeEventListener(MouseEvent.CLICK,this.OnTravelBtnStageMouseClick);
         stage.removeEventListener(MouseEvent.MOUSE_DOWN,this.OnTravelBtnMouseDownOnStage);
      }
      
      override public function Hide(param1:Object = null) : void
      {
         if(this.reopenAfterHide)
         {
            // Complete the game's selection lifecycle without tearing down the display.
            this.reopenAfterHide = false;
            CommunicationManager.SendUIMessage("ClosePieMenu",param1);
            this.reopenTimer.reset();
            this.reopenTimer.start();
            return;
         }
         this.CancelReopen();
         this.freshChoices = null;
         this.mSubmitTimer.reset();
         var _temp_1:* = this.mcInput;
         this.mcInput.text = "";
         this.mcMenu.txtSearchLabel.htmlText = this.mcInput.text;
         _temp_1.focused = 0;
         this.mcInput.focusable = false;
         this.mcMenu.visible = false;
         this.mcMenu.CloseCurrentMenu();
         stage.focus = null;
         FocusHandler.getInstance().setFocus(null);
         InputActionManager.UnregisterAction(this.mInputActionExit);
         InputActionManager.UnregisterAction(this.mInputActionTrigger);
         stage.removeEventListener(FocusEvent.MOUSE_FOCUS_CHANGE,this.OnFocusChange);
         stage.removeEventListener(MouseEvent.CLICK,this.OnStageMouseClick);
         stage.removeEventListener(MouseEvent.MOUSE_DOWN,this.OnMouseDownOnStage);
         if(this.mMenuData)
         {
            mAudioExtension.DispatchHide();
         }
         CommunicationManager.RemoveMessageListener("SetModalVisible",this.HandleSetModalVisible,this);
         CommunicationManager.SendUIMessage("ClosePieMenu",param1);
         if(SystemUtils.UsingController)
         {
            NavManager.Instance.TryFocusBack(this.mInputAdapter);
            this.mInputAdapter.SetContainer(null);
         }
         if(SystemUtils.UsingMouseKeyboard)
         {
            NavManager.Instance.RemoveFromControllerSimulatedStack(mName);
         }
      }
      
      override public function Show(param1:Object = null) : void
      {
         if(this.resumeDisplay)
         {
            this.resumeDisplay = false;
            this.refreshTimeout.reset();
            this.mcMenu.visible = true;
            this.mcMenu.queueBusy = false;
            this.TMFocusPieSearch(null);
            return;
         }
         this.mcInput.focusable = true;
         this.mcInput.focused = 0;
         if(SystemUtils.UsingController && NavManager.Instance.CurrentWidgetName != WidgetName)
         {
            NavManager.Instance.FocusWidgetForward(WidgetName);
         }
         if(SystemUtils.UsingMouseKeyboard)
         {
            NavManager.Instance.AddToControllerSimulatedStack(mName);
         }
         this.mcMenu.visible = true;
         this.HandleToggleTravelButton(false);
         CommunicationManager.AddMessageListener("SetModalVisible",this.HandleSetModalVisible,this);
         mAudioExtension.DispatchShow();
         InputActionManager.RegisterAction(this.mInputActionExit);
         if(this.mInputActionTrigger != null)
         {
            InputActionManager.RegisterAction(this.mInputActionTrigger);
         }
         else
         {
            this.AlwaysHandleSearch();
         }
         stage.addEventListener(FocusEvent.MOUSE_FOCUS_CHANGE,this.OnFocusChange,false,0,true);
         stage.addEventListener(MouseEvent.CLICK,this.OnStageMouseClick,false,0,true);
         stage.addEventListener(MouseEvent.MOUSE_DOWN,this.OnMouseDownOnStage,false,0,true);
      }
      
      protected function HandleSimChanged(param1:Object) : void
      {
         this.StopPendingRefresh();
         if(this.mcMenu.visible)
         {
            CommunicationManager.SendMessage("HidePieMenu",null);
         }
         if(this.btnTravel.visible)
         {
            this.HandleToggleTravelButton(true);
         }
      }
      
      protected function HandleWorldPickDown(param1:Object) : void
      {
         this.StopPendingRefresh();
         var _loc2_:WorldPickResult = new WorldPickResult(param1);
         if(this.mcMenu.visible && _loc2_.pickType != PieMenuConstants.PICK_OBJECT && _loc2_.pickType != PieMenuConstants.PICK_SIM)
         {
            this.isCloseEvent = true;
            CommunicationManager.SendMessage("HidePieMenu",null);
            return;
         }
         if(this.mcMenu.visible)
         {
            CommunicationManager.SendMessage("HidePieMenu",null);
         }
         else
         {
            this.isCloseEvent = false;
         }
         this.mPickResults = _loc2_;
      }
      
      protected function HandleWorldPickUp(param1:Object) : void
      {
         if(!this.mPickResults)
         {
            return;
         }
         if(this.isCloseEvent)
         {
            this.isCloseEvent = false;
            return;
         }
         var _loc2_:int = int(param1["modControl"]);
         var _loc3_:int = int(param1["modAlt"]);
         var _loc4_:int = param1["modShift"] as int;
         _loc4_ = _loc4_ << 1 & 2;
         this.mbShiftOnPickup = _loc4_ != 0;
         var _loc5_:uint = ++this.mLastInteractionRequestId;
         if(_loc5_ == 0)
         {
            _loc5_ = ++this.mLastInteractionRequestId;
         }
         this.isInventoryRequest = false;
         this.choiceArgs = [this.mPickResults.objectId,this.mPickResults.pickType,this.mPickResults.worldPosX,this.mPickResults.worldPosY,this.mPickResults.worldPosZ,this.mPickResults.lotId,this.mPickResults.level,_loc2_,_loc3_,_loc4_,_loc5_,0,0,this.mPickResults.bHasGoHere];
         CommunicationManager.CallGameService("PostServerCommand",{
            "command":"interactions.choices",
            "commandArgs":this.choiceArgs
         });
      }
      
      protected function HandleOptionsValueChanged(param1:Object) : void
      {
         this.mbSocialMenuDisabled = CommunicationManager.CallGameService("OptionsGetValue",{"name":"TradSocialMenuEnabled"});
      }
      
      protected function HandleSetModalVisible(param1:Boolean) : void
      {
         if(param1)
         {
            this.StopPendingRefresh();
            CommunicationManager.SendMessage("HidePieMenu",null);
         }
      }
      
      protected function HandlePieMenuCreate(param1:InteractionMenuData) : void
      {
         if(param1.client_reference_id != this.mLastInteractionRequestId)
         {
            return;
         }
         if(this.reopenRequest != 0 && this.reopenRequest == param1.client_reference_id)
         {
            this.reopenRequest = 0;
            if(param1.disabled_tooltip || !param1.items || param1.items.length == 0 || param1.sim != this.mMenuData.sim)
            {
               this.Hide();
               return;
            }
            // Leave the displayed tree, history, position and search results intact.
            this.freshChoices = param1;
            this.resumeDisplay = true;
            CommunicationManager.SendMessage("ShowPieMenu",{
               "objectId":this.mPickResults.objectId,
               "lotId":this.mPickResults.lotId
            });
            return;
         }
         if(this.freshChoices && param1.client_reference_id == this.freshChoices.client_reference_id)
         {
            return;
         }
         this.freshChoices = null;
         this.lastPieMessage = param1;
         this.lastItems = param1.items;
         var _loc7_:FlyAwayText = null;
         var _loc8_:Point = null;
         if(SystemUtils.UsingController && NavManager.Instance.CurrentFocusable is GameplayCenterDragAdapter)
         {
            CommunicationManager.SendUIMessage("LiveDragEnded");
         }
         if(param1.disabled_tooltip)
         {
            _loc7_ = new FlyAwayText();
            _loc7_.text = param1.disabled_tooltip.toString();
            _loc7_.type = FlyAwayText.FLYAWAY_TEXT_BAD;
            CommunicationManager.SendUIMessage("CreateFlyawayText",_loc7_);
            return;
         }
         var _loc2_:WorldPickResult = this.mPickResults;
         this.lastPickResults = _loc2_;
         var _loc3_:int = _loc2_.pickType;
         if(param1.items.length == 0 || _loc3_ == PieMenuConstants.PICK_MANAGE_OUTFIT)
         {
            return;
         }
         this.tmLastInteractionRequestId = this.mLastInteractionRequestId;
         this.mMenuData = param1;
         var _loc4_:PieMenuBase = this.mcMenu;
         if(this.mbShiftOnPickup)
         {
            _loc4_.btnSettings.visible = true;
         }
         else
         {
            _loc4_.btnSettings.visible = false;
         }
         if(this.isInventoryRequest)
         {
            _loc8_ = globalToLocal(this.itemPosition);
            _loc4_.x = _loc8_.x;
            _loc4_.y = _loc8_.y;
            this.isInventoryRequest = false;
         }
         else
         {
            _loc4_.x = InputUtils.sMouseX - LayoutAPI.ScreenMargin.x;
            _loc4_.y = InputUtils.sMouseY - LayoutAPI.ScreenMargin.y;
         }
         var _loc5_:PieMenuButtonData = new PieMenuButtonData();
         var _loc6_:Boolean = !this.mbSocialMenuDisabled && !this.mbShiftOnPickup && !param1.supress_social_front_page;
         if(_loc2_)
         {
            this.mRoot = InteractionMenuData.GenerateTree(param1,PieMenuTunables.MAX_NUM_OPTIONS,_loc3_ == PieMenuConstants.PICK_SIM,_loc2_.objectId,_loc6_);
            _loc5_.simFirstName = _loc2_.simFirstName;
         }
         else
         {
            this.mRoot = InteractionMenuData.GenerateTree(param1,PieMenuTunables.MAX_NUM_OPTIONS,false,null,_loc6_);
            _loc5_.simFirstName = "";
         }
         _loc5_.data = this.mRoot;
         PieMenuButtonData.HasSocialFrontPage = _loc3_ == PieMenuConstants.PICK_SIM && _loc6_;
         _loc4_.Draw(_loc5_,{"isUpdate":true});
         CommunicationManager.SendMessage("ShowPieMenu",{
            "objectId":_loc2_.objectId,
            "lotId":_loc2_.lotId
         });
      }
      
      protected function HandleForceDisableTravelBtn(param1:Object) : void
      {
         this.HandleToggleTravelButton(false);
         this.mbForceDisableTravelBtn = true;
      }
      
      protected function HandleToggleTravelButton(param1:Object) : void
      {
         var _loc2_:Boolean = false;
         var _loc3_:Array = null;
         var _loc4_:SimPB = null;
         var _loc5_:GameSaveLockUnlock = null;
         var _loc6_:Boolean = false;
         var _loc7_:LocKey = null;
         if(this.mbForceDisableTravelBtn)
         {
            return;
         }
         if(param1 as Boolean)
         {
            if(!this.mcMenu.visible)
            {
               if(!this.btnTravel.visible)
               {
                  this.btnTravel.visible = true;
                  InputActionManager.RegisterAction(this.mInputActionHideTravelBtn);
                  stage.addEventListener(FocusEvent.MOUSE_FOCUS_CHANGE,this.OnTravelBtnFocusChange,false,0,true);
                  stage.addEventListener(MouseEvent.CLICK,this.OnTravelBtnStageMouseClick,false,0,true);
                  stage.addEventListener(MouseEvent.MOUSE_DOWN,this.OnTravelBtnMouseDownOnStage,false,0,true);
               }
               this.SetTravelButtonPosition(this.btnTravel);
               _loc2_ = false;
               _loc3_ = GameplayStateData.SelectableSims;
               for each(_loc4_ in _loc3_)
               {
                  if(_loc4_.id == GameplayStateData.ActiveSimId)
                  {
                     _loc2_ = _loc4_.InZone;
                     break;
                  }
               }
               if(TutorialMode.IsFTUE())
               {
                  _loc2_ = false;
               }
               if(_loc2_)
               {
                  _loc5_ = GameplayStateData.SaveLockUnlockMessage;
                  _loc2_ = !_loc5_ || !_loc5_.is_locked;
                  this.btnTravel.enabled = _loc2_;
                  this.btnTravel.TooltipExt.SetText(!_loc2_ ? _loc5_.lock_reason : KeysGE.LOT_CONTEXT_MENU_TRAVEL);
               }
               else
               {
                  this.btnTravel.enabled = false;
                  this.btnTravel.TooltipExt.SetText(KeysGE.TRAVEL_INVALID_ACTIVE_SIM);
               }
               if(GameplayStateData.IsBlockingSituationRunning)
               {
                  this.btnTravel.enabled = false;
                  _loc6_ = GameplayStateData.IsCareerSituationRunning;
                  _loc7_ = _loc6_ ? KeysGP.TRAVEL_BTN_DISABLED_BY_CAREER : KeysGP.TRAVEL_BTN_DISABLED_BY_EVENT;
                  TooltipExtension.Get(this.btnTravel).SetText(_loc7_);
               }
            }
            if(this.btnTravel.visible)
            {
               if(Ticker.Has(this.btnTravel))
               {
                  Ticker.Reset(this.btnTravel);
               }
               else
               {
                  Ticker.Add(this.btnTravel,PieMenuTunables.TRAVEL_BUTTON_DISMISS_TIMER,this.OnTravelButtonDismissed);
               }
            }
         }
         else if(this.btnTravel.visible)
         {
            this.btnTravel.visible = false;
            Ticker.Remove(this.btnTravel);
            InputActionManager.UnregisterAction(this.mInputActionHideTravelBtn);
            stage.removeEventListener(FocusEvent.MOUSE_FOCUS_CHANGE,this.OnTravelBtnFocusChange);
            stage.removeEventListener(MouseEvent.CLICK,this.OnTravelBtnStageMouseClick);
            stage.removeEventListener(MouseEvent.MOUSE_DOWN,this.OnTravelBtnMouseDownOnStage);
         }
      }
      
      protected function SetTravelButtonPosition(param1:Button) : void
      {
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc2_:Point = LayoutAPI.ScreenMargin;
         var _loc3_:Point = LayoutAPI.GetStageSize(false);
         param1.x = InputUtils.sMouseX - _loc2_.x;
         param1.y = InputUtils.sMouseY - _loc2_.y;
         _loc4_ = param1.width / 2;
         _loc5_ = param1.height / 2;
         var _loc6_:Point = new Point(param1.x - _loc4_,param1.y - _loc5_);
         var _loc7_:Point = new Point(param1.x + _loc4_,param1.y + _loc5_);
         if(_loc6_.x <= _loc2_.x + VirtualCursorConstants.CURSOR_MARGIN_LEFT)
         {
            param1.x += param1.width;
         }
         else if(_loc7_.x >= _loc3_.x - VirtualCursorConstants.CURSOR_MARGIN_RIGHT)
         {
            param1.x -= param1.width;
         }
         if(_loc6_.y <= _loc2_.y + VirtualCursorConstants.CURSOR_MARGIN_TOP)
         {
            param1.y += param1.height;
         }
         else if(_loc7_.y >= _loc3_.y - VirtualCursorConstants.CURSOR_MARGIN_BOTTOM)
         {
            param1.y -= param1.height;
         }
      }
      
      protected function HandleSituationStart(param1:Object) : void
      {
         if(this.btnTravel.visible)
         {
            this.btnTravel.enabled = false;
            (this.btnTravel.GetExtension(TooltipExtension) as TooltipExtension).SetText(KeysGP.TRAVEL_BTN_DISABLED_BY_EVENT);
         }
      }
      
      protected function HandleSituationEnd(param1:Object) : void
      {
         var _loc2_:GameSaveLockUnlock = null;
         if(this.btnTravel.visible)
         {
            _loc2_ = GameplayStateData.SaveLockUnlockMessage;
            this.btnTravel.enabled = !_loc2_.is_locked;
            (this.btnTravel.GetExtension(TooltipExtension) as TooltipExtension).SetText(_loc2_.is_locked ? _loc2_.lock_reason : null);
         }
      }
      
      protected function SubmitInteraction(item:InteractionMenuItem) : void
      {
         var choices:InteractionMenuData = this.freshChoices ? this.freshChoices : this.mMenuData;
         CommunicationManager.CallGameService("PostServerCommand",{
            "command":"interactions.select",
            "commandArgs":[item.id,choices.server_reference_id]
         });
      }

      private var choiceArgs:Array;
      private var reopenTimer:Timer = new Timer(120,1);
      private var reopenAfterHide:Boolean = false;
      private var reopenRequest:uint = 0;
      private var freshChoices:InteractionMenuData;
      private var resumeDisplay:Boolean = false;
      private var refreshTimeout:Timer = new Timer(5000,1);

      private function RefreshExpired(event:TimerEvent) : void
      {
         if(this.mcMenu.queueBusy)
         {
            this.StopPendingRefresh();
         }
      }

      private function ResolveChoice(displayed:InteractionMenuItem) : InteractionMenuItem
      {
         if(!this.freshChoices)
         {
            return displayed;
         }
         var match:InteractionMenuItem = null;
         for each(var candidate:InteractionMenuItem in this.freshChoices.items)
         {
            if(candidate.affordance_id == displayed.affordance_id &&
               String(candidate.target_ids) == String(displayed.target_ids) &&
               candidate.loc_string.toString() == displayed.loc_string.toString())
            {
               // IDs are scoped to one response. Never guess between duplicates.
               if(match || candidate.bDisabled)
               {
                  return null;
               }
               match = candidate;
            }
         }
         return match;
      }

      private function StopPendingRefresh() : void
      {
         if(this.mcMenu.queueBusy)
         {
            this.reopenAfterHide = false;
            this.Hide();
         }
      }

      private function CancelReopen() : void
      {
         this.refreshTimeout.reset();
         this.resumeDisplay = false;
         this.reopenTimer.reset();
         this.reopenAfterHide = false;
         if(this.reopenRequest != 0)
         {
            ++this.mLastInteractionRequestId;
            this.reopenRequest = 0;
         }
      }

      private function RequestFreshMenu(event:TimerEvent) : void
      {
         if(!this.mcMenu.queueBusy || !this.choiceArgs || this.choiceArgs[10] != this.mLastInteractionRequestId)
         {
            return;
         }
         this.reopenRequest = ++this.mLastInteractionRequestId;
         if(this.reopenRequest == 0)
         {
            this.reopenRequest = ++this.mLastInteractionRequestId;
         }
         this.choiceArgs[10] = this.reopenRequest;
         CommunicationManager.CallGameService("PostServerCommand",{
            "command":"interactions.choices",
            "commandArgs":this.choiceArgs
         });
      }

      protected function OnOptionSelected(param1:PieMenuEvent) : void
      {
         var _loc2_:InteractionMenuItem = param1.data as InteractionMenuItem;
         if(_loc2_.bDisabled)
         {
            return;
         }
         _loc2_ = this.ResolveChoice(_loc2_);
         if(!_loc2_)
         {
            if(!this.mcMenu.queueSelection)
            {
               CommunicationManager.SendMessage("HidePieMenu",null);
            }
            return;
         }
         // HidePieMenu may synchronously reset selection state. Remember the click first.
         var keepOpen:Boolean = this.mcMenu.queueSelection && this.choiceArgs != null && this.choiceArgs[10] == this.mLastInteractionRequestId;
         if(keepOpen)
         {
            this.mcMenu.queueBusy = true;
            this.reopenAfterHide = true;
            this.refreshTimeout.reset();
            this.refreshTimeout.start();
         }
         this.SubmitInteraction(_loc2_);
         CommunicationManager.SendMessage("HidePieMenu",{"isOptionSelected":true});
         if(!keepOpen && this.mPickResults.mObjectInventoryId)
         {
            CommunicationManager.CallUIService("CloseObjectInventory",{});
         }
      }
      
      protected function OnMenuCancelled(param1:PieMenuEvent) : void
      {
         CommunicationManager.SendMessage("HidePieMenu",null);
      }
      
      protected function OnTravelButtonClicked(param1:PushButtonEvent) : void
      {
         if(!this.btnTravel.enabled || GameStateFlags.IsBetweenStates)
         {
            return;
         }
         if(param1.buttonIdx == MouseEventEx.LEFT_BUTTON)
         {
            CommunicationManager.SendMessage("SetAllowSimSwitch",false);
            GameStateFlags.IsBetweenStates = CommunicationManager.CallGameService("GoToNeighborhoodTravel");
            if(GameStateFlags.IsBetweenStates)
            {
               this.HandleToggleTravelButton(false);
            }
            else
            {
               CommunicationManager.SendMessage("SetAllowSimSwitch",true);
            }
         }
      }
      
      protected function OnTravelButtonDismissed(param1:TickerEvent) : void
      {
         this.HandleToggleTravelButton(false);
      }
      
      protected function OnOpenPieMenu(param1:Object) : void
      {
         this.StopPendingRefresh();
         var _loc2_:uint = ++this.mLastInteractionRequestId;
         if(_loc2_ == 0)
         {
            _loc2_ = ++this.mLastInteractionRequestId;
         }
         this.isInventoryRequest = true;
         var _loc3_:String = param1["objectId"] as String;
         _loc3_ = _loc3_ ? _loc3_ : "0";
         this.itemPosition = new Point(param1["posX"],param1["posY"]);
         this.itemPosition.x -= LayoutAPI.ScreenMargin.x;
         this.itemPosition.y -= LayoutAPI.ScreenMargin.y;
         var _loc4_:Object = param1["requestType"];
         var _loc5_:int = _loc4_ ? _loc4_ as int : PieMenuConstants.PICK_OBJECT;
         this.mPickResults = new WorldPickResult();
         this.mPickResults.pickType = _loc5_;
         this.mPickResults.objectId = _loc3_;
         var _loc6_:String = "0";
         if("inventoryObjectId" in param1 && Boolean(param1.inventoryObjectId))
         {
            _loc6_ = param1.inventoryObjectId;
            this.mPickResults.mObjectInventoryId = _loc6_;
         }
         var _loc8_:Array = [_loc3_,_loc5_,0,0,0,0,0,0,0,0,_loc2_,_loc6_,0,false];
         // Personal items have a null inventoryObjectId. Other panels share this entry point.
         // Keep the original item and container IDs, changing only the request ID on refresh.
         this.choiceArgs = _loc5_ == PieMenuConstants.PICK_OBJECT && _loc3_ != "0" && ("inventoryObjectId" in param1) ? _loc8_ : null;
         CommunicationManager.CallGameService("PostServerCommand",{
            "command":"interactions.choices",
            "commandArgs":_loc8_
         });
      }
      
      protected function DebugCommandCloseInteractionMenu(param1:Array, param2:Object, param3:String) : void
      {
         CommunicationManager.SendMessage("HidePieMenu",null);
      }
      
      protected function HandleEscapeKey() : Boolean
      {
         this.StopPendingRefresh();
         CommunicationManager.SendMessage("HidePieMenu",null);
         return false;
      }
      
      protected function HandleHideTravelBtn() : Boolean
      {
         this.HandleToggleTravelButton(false);
         return false;
      }
      
      protected function OnFocusChange(param1:FocusEvent) : void
      {
         if(!DisplayObjectUtils.IsParent(this,param1.relatedObject))
         {
            CommunicationManager.SendMessage("HidePieMenu",null);
         }
      }
      
      protected function OnStageMouseClick(param1:MouseEvent) : void
      {
         var _loc2_:MouseEventEx = param1 as MouseEventEx;
         if(Boolean(_loc2_) && _loc2_.buttonIdx == MouseEventEx.RIGHT_BUTTON)
         {
            CommunicationManager.SendMessage("HidePieMenu",null);
         }
      }
      
      protected function OnMouseDownOnStage(param1:MouseEvent) : void
      {
         var _loc2_:MouseEventEx = param1 as MouseEventEx;
         if(Boolean(_loc2_) && (_loc2_.buttonIdx == MouseEventEx.RIGHT_BUTTON || _loc2_.buttonIdx == MouseEventEx.MIDDLE_BUTTON))
         {
            this.StopPendingRefresh();
            CommunicationManager.SendMessage("HidePieMenu",null);
         }
      }
      
      protected function OnTravelBtnFocusChange(param1:FocusEvent) : void
      {
         if(!DisplayObjectUtils.IsParent(this,param1.relatedObject))
         {
            this.HandleToggleTravelButton(false);
         }
      }
      
      protected function OnTravelBtnStageMouseClick(param1:MouseEvent) : void
      {
         var _loc2_:MouseEventEx = param1 as MouseEventEx;
         if(Boolean(_loc2_) && _loc2_.buttonIdx == MouseEventEx.RIGHT_BUTTON)
         {
            this.HandleToggleTravelButton(false);
         }
      }
      
      protected function OnTravelBtnMouseDownOnStage(param1:MouseEvent) : void
      {
         var _loc2_:MouseEventEx = param1 as MouseEventEx;
         if(Boolean(_loc2_) && (_loc2_.buttonIdx == MouseEventEx.RIGHT_BUTTON || _loc2_.buttonIdx == MouseEventEx.MIDDLE_BUTTON))
         {
            this.HandleToggleTravelButton(false);
         }
      }
      
      protected function InitGamepad() : void
      {
         this.mInputAdapter = new DynamicOmnidirectionalAdapter(null);
         this.mInputAdapter.OnBackCall(this.GoBack);
         AddMessageListener("GamepadFocusPieMenu",this.HandleGamepadFocusPieMenu);
         if(SystemUtils.UsingMouseKeyboard)
         {
            AddMessageListener("UsingControllerToggled",this.HandleUsingControllerToggled);
         }
      }
      
      protected function GoBack() : void
      {
         this.mcMenu.GoBack();
      }
      
      override public function Enter(param1:EnterParams = null) : IInputFocusable
      {
         AddMessageListener("CursorModeToggled",this.HandleCursorModeToggled);
         return this.mInputAdapter.Enter(param1);
      }
      
      override public function Exit() : void
      {
         super.Exit();
         this.mInputAdapter.Exit();
      }
      
      override public function OnExited() : void
      {
         super.OnExited();
         RemoveMessageListener("CursorModeToggled",this.HandleCursorModeToggled);
      }
      
      override public function OnEntered(param1:EnterParams = null) : void
      {
         if(CommunicationManager.CallUIService("IsModalVisible"))
         {
            CommunicationManager.SendMessage("HidePieMenu",null);
            return;
         }
         super.OnEntered(param1);
         if(param1.mDirection == NavDirection.BACK && !this.mcMenu.visible)
         {
            NavManager.Instance.TryFocusBack(this.mInputAdapter);
         }
      }
      
      protected function HandleCursorModeToggled() : void
      {
         CommunicationManager.SendMessage("HidePieMenu",null);
         this.HandleToggleTravelButton(false);
      }
      
      protected function HandleGamepadFocusPieMenu() : void
      {
         if(!this.mInputAdapter.GetContainer())
         {
            this.mInputAdapter.SetContainer(this.mcMenu);
         }
         this.mInputAdapter.ResetHighlight();
      }
      
      protected function HandleUsingControllerToggled() : void
      {
         var _loc1_:Button = null;
         if(SystemUtils.UsingController)
         {
            if(!this.mInputAdapter.GetContainer())
            {
               this.mInputAdapter.SetContainer(this.mcMenu);
            }
            _loc1_ = this.mcMenu.GetCurrentMouseOverButton();
            if(_loc1_)
            {
               this.mInputAdapter.SetHighlightedObject(_loc1_);
            }
            else
            {
               this.mInputAdapter.ResetHighlight();
            }
         }
      }
      
      protected function HandlePieMenuSearch(param1:String, param2:InteractionMenuData) : void
      {
         InputActionManager.UnregisterAction(this.mInputActionExit);
         InputActionManager.UnregisterAction(this.mInputActionTrigger);
         param1 = param1.toLowerCase();
         var _loc3_:* = new Array();
         if(param1.length > 0)
         {
            this.categoryMap = new Dictionary();
            for each(var _loc4_ in this.lastItems)
            {
               if(_loc4_.loc_string.toString().toLowerCase().indexOf(param1) > -1)
               {
                  _loc4_ = this.ClonePieMenuItem(_loc4_);
                  if(this.categoryMap[_loc4_.category_key] == null)
                  {
                     this.categoryMap[_loc4_.category_key] = 0;
                  }
                  this.categoryMap[_loc4_.category_key] += 1;
                  _loc3_.push(_loc4_);
               }
            }
            for each(_loc4_ in _loc3_)
            {
               if(_loc3_.length < 10)
               {
                  _loc4_.category_key = null;
               }
               else if(this.categoryMap[_loc4_.category_key] <= 1)
               {
                  _loc4_.category_key = null;
               }
            }
         }
         else
         {
            for each(_loc4_ in this.lastItems)
            {
               if(_loc4_.loc_string.toString().toLowerCase().indexOf(param1) > -1)
               {
                  _loc3_.push(_loc4_);
               }
            }
         }
         param2.items = _loc3_;
         var _loc7_:FlyAwayText = null;
         var _loc8_:Point = null;
         if(SystemUtils.UsingController && NavManager.Instance.CurrentFocusable is GameplayCenterDragAdapter)
         {
            CommunicationManager.SendUIMessage("LiveDragEnded");
         }
         var _loc10_:WorldPickResult = this.lastPickResults;
         _loc3_ = _loc10_.pickType;
         if(param2.items.length == 0 || _loc3_ == PieMenuConstants.PICK_MANAGE_OUTFIT)
         {
            return;
         }
         this.mMenuData = param2;
         _loc4_ = this.mcMenu;
         if(this.isInventoryRequest)
         {
            _loc8_ = globalToLocal(this.itemPosition);
            _loc4_.x = _loc8_.x;
            _loc4_.y = _loc8_.y;
            this.isInventoryRequest = false;
         }
         // Filtering should retain the current screen anchor.
         var _loc5_:PieMenuButtonData = new PieMenuButtonData();
         var _loc6_:Boolean = !this.mbSocialMenuDisabled && !this.mbShiftOnPickup && !param2.supress_social_front_page;
         if(_loc10_)
         {
            this.mRoot = InteractionMenuData.GenerateTree(param2,PieMenuTunables.MAX_NUM_OPTIONS,_loc3_ == PieMenuConstants.PICK_SIM,_loc10_.objectId,false);
            _loc5_.simFirstName = param2.simFirstName;
         }
         else
         {
            this.mRoot = InteractionMenuData.GenerateTree(param2,PieMenuTunables.MAX_NUM_OPTIONS,false,null,false);
            _loc5_.simFirstName = "";
         }
         _loc5_.data = this.mRoot;
         PieMenuButtonData.HasSocialFrontPage = _loc3_ == PieMenuConstants.PICK_SIM && _loc6_;
         _loc4_.Draw(_loc5_,{"isUpdate":true});
         CommunicationManager.SendMessage("ShowPieMenu",{
            "objectId":_loc10_.objectId,
            "lotId":_loc10_.lotId
         });
      }
      
      public function OnKeyPress(param1:KeyboardEvent) : void
      {
         if(this.pendingSearchActivation == true)
         {
            this.pendingSearchActivation = false;
            return;
         }
         if(param1.keyCode > KeyCodes.HOME && param1.keyCode < 41)
         {
            CommunicationManager.CallGameService("SetTextFieldInput",true);
            var _temp_3:* = this.mcInput.textField;
            var _temp_2:* = this.mcInput.htmlText.length;
            _temp_3.setSelection(_temp_2,_temp_2);
            return;
         }
         if(param1.keyCode == KeyCodes.ENTER)
         {
            CommunicationManager.SendUIMessage("TMSelectSingleOption",param1);
            return;
         }
         if(param1.keyCode == KeyCodes.ESC)
         {
            this.HandleEscapeKey();
            return;
         }
         this.mSubmitTimer.reset();
         if(param1.altKey)
         {
            if(param1.keyCode == KeyCodes.TILDE || param1.keyCode == KeyCodes.ZERO)
            {
               CommunicationManager.CallGameService("PostServerCommand",{
                  "command":"clock.toggle_pause_unpause",
                  "commandArgs":[]
               });
               return;
            }
            if(param1.keyCode == KeyCodes.ONE)
            {
               CommunicationManager.CallGameService("PostServerCommand",{
                  "command":"clock.setspeed",
                  "commandArgs":["one"]
               });
               return;
            }
            if(param1.keyCode == KeyCodes.TWO)
            {
               CommunicationManager.CallGameService("PostServerCommand",{
                  "command":"clock.setspeed",
                  "commandArgs":["two"]
               });
               return;
            }
            if(param1.keyCode == KeyCodes.THREE)
            {
               CommunicationManager.CallGameService("PostServerCommand",{
                  "command":"clock.setspeed",
                  "commandArgs":["three"]
               });
               return;
            }
         }
         this.mSubmitTimer.start();
         this.mcMenu.txtSearchLabel.htmlText = "<b>" + this.mcInput.text + "</b>";
      }
      
      public function TMFocusPieSearch(param1:Object) : void
      {
         this.mcInput.focused = 0;
         this.mcInput.focused = 1;
      }
      
      public function OnSubmitTimerComplete(param1:TimerEvent) : void
      {
         if(this.mcMenu.queueBusy)
         {
            this.mSubmitTimer.reset();
            this.mSubmitTimer.start();
            return;
         }
         this.mcInput.focused = 0;
         this.HandlePieMenuSearch(this.mcInput.text,this.lastPieMessage);
      }
      
      public function OnKeySpam(param1:KeyboardEvent) : void
      {
         if(param1.keyCode > KeyCodes.HOME && param1.keyCode < 41)
         {
            CommunicationManager.CallGameService("SetTextFieldInput",false);
         }
      }
      
      public function ClonePieMenuData(param1:Object) : InteractionMenuData
      {
         var _loc3_:* = param1.items;
         var _loc2_:InteractionMenuData = new InteractionMenuData(param1);
         _loc2_.items = _loc3_;
         return _loc2_;
      }
      
      public function ClonePieMenuItem(param1:InteractionMenuItem) : InteractionMenuItem
      {
         var _loc3_:LocKey = param1.loc_string;
         var _loc2_:InteractionMenuItem = new InteractionMenuItem(param1);
         _loc2_.loc_string = _loc3_;
         _loc2_.affordance_id = param1.affordance_id;
         _loc2_.target_ids = param1.target_ids;
         _loc2_.id = param1.id;
         _loc2_.icons = param1.icons;
         _loc2_.icon_infos = param1.icon_infos;
         _loc2_.icon = param1.icon;
         _loc2_.category_key = param1.category_key;
         _loc2_.disabled_text = param1.disabled_text;
         _loc2_.success_tooltip = param1.success_tooltip;
         return _loc2_;
      }
      
      protected function HandleEnableSearch() : Boolean
      {
         this.mcInput.focused = 1;
         stage.focus = this.mcInput;
         var _temp_2:* = this.mcInput.textField;
         var _temp_1:* = this.mcInput.htmlText.length;
         _temp_2.setSelection(_temp_1,_temp_1);
         this.mcMenu.txtSearchLabel.htmlText = "Search for...";
         this.pendingSearchActivation = true;
         return undefined;
      }
      
      protected function OnSettingsButtonClick(param1:PushButtonEvent) : void
      {
         CommunicationManager.SendUIMessage("ShowDialog",{
            "type":DialogTypes.TWO_BUTTON,
            "title":"Smarter Pie Menu Settings",
            "description":"Various configurable options for SPM.\nChange the search text size or how the search mode is activated.",
            "optionOneText":"Change Search Mode",
            "optionOneCallback":this.SettingsChangeSearchModeClick,
            "optionTwoText":"Change Search Text Size",
            "optionTwoCallback":this.SettingsChangeSearchFontClick,
            "closeText":Keys.GENERIC_CANCEL.toString(),
            "closeCallback":this.ResetUIScalingDialogCancel
         });
      }
      
      protected function SettingsChangeSearchModeClick() : void
      {
         var _loc1_:String = "[ ] Always On";
         var _loc2_:String = "[ ] T Key";
         var _loc3_:String = "[ ] Enter Key";
         if(this.searchMode == KeyCodes.ENTER)
         {
            _loc3_ = "[X] Enter Key";
         }
         else if(this.searchMode == KeyCodes.T)
         {
            _loc2_ = "[X] T Key";
         }
         else
         {
            _loc1_ = "[X] Always On";
         }
         CommunicationManager.SendUIMessage("ShowDialog",{
            "type":DialogTypes.THREE_BUTTON,
            "title":"Change Search Mode",
            "description":"Select your preferred option for triggering the pie menu\'s search function\n\nAlways On means you can search any time the pie menu is open.\nAlternatively, use the T key or Enter key to activate the search.",
            "optionOneText":_loc1_,
            "optionOneCallback":this.SettingsChangeSearchModeAlways,
            "optionTwoText":_loc2_,
            "optionTwoCallback":this.SettingsChangeSearchModeT,
            "optionThreeText":_loc3_,
            "optionThreeCallback":this.SettingsChangeSearchModeEnter
         });
      }
      
      protected function SettingsChangeSearchFontClick() : void
      {
         var _loc1_:String = "[ ] Normal";
         var _loc2_:String = "[ ] Large";
         if(this.searchFontSize == "Large")
         {
            _loc2_ = "[X] Large";
         }
         else
         {
            _loc1_ = "[X] Normal";
         }
         CommunicationManager.SendUIMessage("ShowDialog",{
            "type":DialogTypes.TWO_BUTTON,
            "title":"Change Search Text Size",
            "description":"Various configurable options for SPM.\nChange the search text size or how the search mode is activated.",
            "optionOneText":_loc1_,
            "optionOneCallback":this.SettingsChangeSearchFontNormal,
            "optionTwoText":_loc2_,
            "optionTwoCallback":this.SettingsChangeSearchFontLarge,
            "closeText":Keys.GENERIC_CANCEL.toString(),
            "closeCallback":this.ResetUIScalingDialogCancel
         });
      }
      
      protected function SettingsChangeSearchModeAlways() : void
      {
         UISettings.AccountSettings.SetValue("tm.spm.piesearchtrigger",-1);
         this.SetTriggerMode(-1);
      }
      
      protected function SettingsChangeSearchModeT() : void
      {
         UISettings.AccountSettings.SetValue("tm.spm.piesearchtrigger",KeyCodes.T);
         this.SetTriggerMode(KeyCodes.T);
      }
      
      protected function SettingsChangeSearchModeEnter() : void
      {
         UISettings.AccountSettings.SetValue("tm.spm.piesearchtrigger",KeyCodes.ENTER);
         this.SetTriggerMode(KeyCodes.ENTER);
      }
      
      public function LoadTriggerMode() : void
      {
         var _loc2_:Object = UISettings.AccountSettings.GetValue("tm.spm.piesearchtrigger",ExchangeData.LocalOriginId);
         this.SetTriggerMode(_loc2_);
      }
      
      public function SetTriggerMode(param1:int) : void
      {
         if(this.mInputActionTrigger != null)
         {
            InputActionManager.UnregisterAction(this.mInputActionTrigger);
         }
         if(param1 == KeyCodes.ENTER)
         {
            this.mInputActionTrigger = InputAction.WhenTriggered(InputTrigger.FromKeyBinding(KeyCodes.ENTER)).CallFunction(this.HandleEnableSearch).SetPriority(InputActionPriorities.ESC_PIE_MENU);
            this.searchMode = KeyCodes.ENTER;
         }
         else if(param1 == KeyCodes.T)
         {
            this.mInputActionTrigger = InputAction.WhenTriggered(InputTrigger.FromKeyBinding(KeyCodes.T)).CallFunction(this.HandleEnableSearch).SetPriority(InputActionPriorities.ESC_PIE_MENU);
            this.searchMode = KeyCodes.T;
         }
         else
         {
            this.mInputActionTrigger = null;
            this.searchMode = null;
         }
      }
      
      protected function SettingsChangeSearchFontLarge() : void
      {
         UISettings.AccountSettings.SetValue("tm.spm.piesearchfontsize","Large");
         this.SetFontSize("Large");
      }
      
      protected function SettingsChangeSearchFontNormal() : void
      {
         UISettings.AccountSettings.SetValue("tm.spm.piesearchfontsize","Normal");
         this.SetFontSize("Normal");
      }
      
      public function LoadFontSize() : void
      {
         this.searchFontSize = "Normal";
         var _loc2_:Object = UISettings.AccountSettings.GetValue("tm.spm.piesearchfontsize",ExchangeData.LocalOriginId);
         this.SetFontSize(_loc2_);
      }
      
      public function SetFontSize(param1:String) : void
      {
         if(param1 == "Large")
         {
            if(this.searchFontSize == "Normal")
            {
               this.mcMenu.txtSearchLabel.scaleX = 1.25;
               this.mcMenu.txtSearchLabel.scaleY = 1.25;
               this.mcMenu.txtSearchLabel.x -= 40;
               this.mcMenu.txtSearchLabel.y -= 5;
               this.searchFontSize = "Large";
            }
         }
         else if(param1 == "Normal")
         {
            if(this.searchFontSize == "Large")
            {
               this.mcMenu.txtSearchLabel.scaleX = 1;
               this.mcMenu.txtSearchLabel.scaleY = 1;
               this.mcMenu.txtSearchLabel.x += 40;
               this.mcMenu.txtSearchLabel.y += 5;
               this.searchFontSize = "Normal";
            }
         }
      }
      
      public function AlwaysHandleSearch() : Boolean
      {
         this.mcInput.focused = 1;
         stage.focus = this.mcInput;
         var _temp_2:* = this.mcInput.textField;
         var _temp_1:* = this.mcInput.htmlText.length;
         _temp_2.setSelection(_temp_1,_temp_1);
         return undefined;
      }
   }
}

