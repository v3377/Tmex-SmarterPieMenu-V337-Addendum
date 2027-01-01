package widgets.Gameplay.PieMenu
{
   import flash.display.InteractiveObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import gamedata.Gameplay.InteractionMenu.InteractionCategory;
   import gamedata.Gameplay.InteractionMenu.InteractionMenuData;
   import gamedata.Gameplay.InteractionMenu.InteractionMenuItem;
   import gamedata.Gameplay.PieMenu.PieMenuButtonData;
   import olympus.controls.GUIComponent;
   import olympus.core.cursors.Cursors;
   import olympus.core.widget.Margin;
   import olympus.events.PushButtonEvent;
   import olympus.gamepad.LayoutAPI;
   import olympus.gui.buttons.IconButton;
   import olympus.io.CommunicationManager;
   import olympus.utils.LibraryUtils;
   import olympus.utils.MovieClipUtils;
   import olympus.utils.SystemUtils;
   import scaleform.gfx.MouseEventEx;
   import widgets.Gameplay.PieMenu.constants.PieMenuTunables;
   import widgets.Gameplay.PieMenu.controls.BackButton;
   import widgets.Gameplay.PieMenu.controls.PieMenuButton;
   import widgets.Gameplay.events.PieMenuEvent;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol85")]
   public class PieMenuBase extends GUIComponent
   {
      
      public var mcNub0:MovieClip;
      
      public var mcNub1:MovieClip;
      
      public var mcNub2:MovieClip;
      
      public var mcNub3:MovieClip;
      
      public var mcNub4:MovieClip;
      
      public var mcNub5:MovieClip;
      
      public var mcNub6:MovieClip;
      
      public var mcNub7:MovieClip;
      
      public var mcNub8:MovieClip;
      
      public var mcHitArea0:MovieClip;
      
      public var mcHitArea1:MovieClip;
      
      public var mcHitArea2:MovieClip;
      
      public var mcHitArea3:MovieClip;
      
      public var mcHitArea4:MovieClip;
      
      public var mcHitArea5:MovieClip;
      
      public var mcHitArea6:MovieClip;
      
      public var mcHitArea7:MovieClip;
      
      public var mcHitArea8:MovieClip;
      
      public var mcWedgeHitArea:MovieClip;
      
      public var mcBackground:MovieClip;
      
      public var mcBackButton:BackButton;
      
      protected var mNubClips:Vector.<MovieClip> = new Vector.<MovieClip>(PieMenuTunables.MAX_NUM_OPTIONS,true);
      
      protected var mHitAreas:Vector.<MovieClip> = new Vector.<MovieClip>(PieMenuTunables.MAX_NUM_OPTIONS,true);
      
      protected var mButtons:Vector.<PieMenuButton> = new Vector.<PieMenuButton>(PieMenuTunables.MAX_NUM_OPTIONS,true);
      
      protected var mCurrentCategory:PieMenuButtonData;
      
      protected var mCategoryStack:Vector.<PieMenuButtonData> = new Vector.<PieMenuButtonData>();
      
      protected var mPreviousOptionIndex:int = -1;
      
      protected var mbVisualizerOn:Boolean;
      
      protected var mbDebugMode:Boolean;
      
      protected var mCloseMenuOnCenterClick:Boolean;
      
      protected var mbAnimatingIn:Boolean;
      
      protected var mbAnimatingOut:Boolean;
      
      protected var mbFireAnimateIn:Boolean;
      
      protected var mCurrentFrameLabel:String;
      
      protected var mSelectedButtonData:PieMenuButtonData;
      
      protected var mbIsPreviousMoreChoices:Boolean;
      
      public var txtSearchLabel:TextField;
      
      public var queueBusy:Boolean = false;
      public var queueSelection:Boolean = false;
      public var buttonCount:int = 0;
      
      public var btnSettings:IconButton;
      
      public function PieMenuBase()
      {
         addFrameScript(0,this.frame1,8,this.frame9,17,this.frame18,24,this.frame25,34,this.frame35,41,this.frame42,52,this.frame53,59,this.frame60,71,this.frame72,78,this.frame79,91,this.frame92,98,this.frame99,112,this.frame113,119,this.frame120,134,this.frame135,141,this.frame142,157,this.frame158,164,this.frame165,181,this.frame182,188,this.frame189,197,this.frame198,207,this.frame208,219,this.frame220,226,this.frame227,239,this.frame240,246,this.frame247,260,this.frame261,267,this.frame268,282,this.frame283,289,this.frame290,305,this.frame306,312,this.frame313,329,this.frame330,336,this.frame337);
         super();
      }
      
      override protected function ConfigUI() : void
      {
         super.ConfigUI();
         this.InitializeButtons();
         this.ReassignVectors();
         this.txtSearchLabel.autoSize = TextFieldAutoSize.CENTER;
         CommunicationManager.AddMessageListener("TMSelectSingleOption",this.TMSelectSingleOption,this);
         var _loc1_:Sprite = this.btnSettings;
         _loc1_.Image = "10987203081003791105";
         _loc1_.visible = false;
         _loc1_.scaleX = 0.7;
         _loc1_.scaleY = 0.7;
      }
      
      public function Draw(param1:Object, param2:Object = null) : void
      {
         var _loc9_:PieMenuButton = null;
         var _loc10_:Number = NaN;
         var _loc11_:Boolean = false;
         var _loc12_:Number = NaN;
         var _loc13_:String = null;
         var _loc3_:Boolean = Boolean(param2["isUpdate"]);
         if(_loc3_)
         {
            this.mCurrentCategory = param1 as PieMenuButtonData;
            this.mCurrentCategory.globalPosition = localToGlobal(new Point(0,0)).subtract(LayoutAPI.ScreenMargin);
            this.mCategoryStack.length = 0;
            this.mbIsPreviousMoreChoices = false;
         }
         this.RepositionMenu(this.mCurrentCategory.globalPosition);
         var _loc4_:PieMenuButtonData = this.mCurrentCategory;
         var _loc5_:InteractionCategory = _loc4_.data as InteractionCategory;
         if(!_loc5_ || _loc5_.items.length == 0)
         {
            return;
         }
         var _loc6_:Array = _loc5_.items;
         var _loc7_:int = int(_loc6_.length);
         var _loc8_:Vector.<PieMenuButton> = this.mButtons;
         for each(_loc9_ in _loc8_)
         {
            if(_loc9_.parent)
            {
               _loc9_.parent.removeChild(_loc9_);
            }
         }
         gotoAndPlay(PieMenuTunables.EMPTY_FRAME_LABEL);
         this.mcBackButton.Draw(this.mCurrentCategory);
         this.mcBackButton.visible = this.mCategoryStack.length > 0 && (!_loc5_.IsMoreChoicesCategory() || _loc5_.IsMoreChoicesCategory() && _loc5_.RootCategory != null || this.mCategoryStack.length == 1 && _loc5_.IsMoreChoicesCategory() && PieMenuButtonData.HasSocialFrontPage);
         _loc10_ = Number(PieMenuTunables.MAX_LENGTH_BEFORE_OFFSET[_loc7_ - 1]);
         _loc11_ = false;
         _loc12_ = this.mcBackButton.GetOriginalSize();
         if(this.mcBackButton.visible && _loc10_ != 0 && _loc12_ >= _loc10_)
         {
            _loc11_ = true;
         }
         if(_loc7_ > 1)
         {
            _loc13_ = PieMenuTunables.FRAME_LABEL_PREFIXES + _loc7_.toString();
            if(_loc11_)
            {
               _loc13_ += PieMenuTunables.FRAME_LABEL_OFFSET_POSTFIX;
            }
         }
         else
         {
            _loc13_ = _loc3_ ? PieMenuTunables.GO_HERE_ONE_OPTION : PieMenuTunables.FRAME_LABEL_PREFIXES + _loc7_.toString();
         }
         this.mCurrentFrameLabel = _loc13_;
         this.mbAnimatingIn = false;
         this.mbAnimatingOut = false;
         gotoAndPlay(_loc13_);
         this.mbAnimatingIn = true;
         _loc13_ += PieMenuTunables.FRAME_LABEL_APPEAR_IN_END_POSTFIX;
         MovieClipUtils.AddFrameScript(this,_loc13_,this.AnimateInComplete);
         if(SystemUtils.UsingConsoleInputMode)
         {
            for each(_loc9_ in _loc8_)
            {
               _loc9_.RefreshStatePrefix();
            }
         }
         this.ReassignVectors();
         this.UpdateOptionButtons(_loc6_);
         this.CalculateSizeAndPosition(_loc6_);
         this.mcBackground.visible = true;
         this.mcWedgeHitArea.alpha = this.mbVisualizerOn ? 1 : 0;
      }
      
      public function CloseCurrentMenu() : void
      {
         this.queueBusy = false;
         this.queueSelection = false;
         this.HideOptions();
         this.visible = false;
         mouseChildren = mouseEnabled = false;
      }
      
      protected function InitializeButtons() : void
      {
         var _loc4_:PieMenuButton = null;
         var _loc1_:int = PieMenuTunables.MAX_NUM_OPTIONS;
         var _loc2_:Class = LibraryUtils.GetLibraryClass(LibraryUtils.GUI_IMAGE);
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_)
         {
            _loc4_ = new PieMenuButton(_loc2_);
            _loc4_.visible = false;
            if(!SystemUtils.UsingController)
            {
               // Read raw buttons before the standard left-only PRESS filter.
               _loc4_.addEventListener(MouseEvent.MOUSE_DOWN,this.OnQueuePress,false,10,true);
               _loc4_.addEventListener("middleMouseDown",this.OnQueuePress,false,10,true);
               _loc4_.addEventListener(PushButtonEvent.PRESS,this.OnPieMenuButtonClick,false,0,true);
            }
            else
            {
               _loc4_.addEventListener(PushButtonEvent.CLICK,this.OnPieMenuButtonClick,false,0,true);
            }
            this.mButtons[_loc3_] = _loc4_;
            _loc3_++;
         }
         this.mcBackButton.addEventListener(PushButtonEvent.PRESS,this.OnBackButtonClick,false,0,true);
      }
      
      protected function ReassignVectors() : void
      {
         var _loc1_:int = PieMenuTunables.MAX_NUM_OPTIONS;
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            this.mNubClips[_loc2_] = this["mcNub" + _loc2_];
            this.mHitAreas[_loc2_] = this["mcHitArea" + _loc2_];
            _loc2_++;
         }
         var _loc3_:MovieClip = this.mcWedgeHitArea;
         if(_loc3_)
         {
            _loc3_.addEventListener(MouseEvent.ROLL_OVER,this.OnMouseMoveOnHitArea,false,0,true);
            _loc3_.addEventListener(MouseEvent.MOUSE_MOVE,this.OnMouseMoveOnHitArea,false,0,true);
            _loc3_.addEventListener(MouseEvent.ROLL_OUT,this.OnMouseOutOnHitArea,false,0,true);
            // Catch wheel presses before the radial area forwards a synthetic left press.
            _loc3_.addEventListener(MouseEvent.MOUSE_DOWN,this.OnQueuePress,false,10,true);
            _loc3_.addEventListener("middleMouseDown",this.OnQueuePress,false,10,true);
            _loc3_.addEventListener(MouseEvent.MOUSE_DOWN,this.OnMouseUpOnHitArea,false,0,true);
         }
      }
      
      protected function UpdateOptionButtons(param1:Array) : void
      {
         var _loc7_:MovieClip = null;
         var _loc8_:PieMenuButton = null;
         var _loc9_:PieMenuButtonData = null;
         var _loc10_:Point = null;
         if(!param1)
         {
            return;
         }
         param1.sort(InteractionMenuData.OptionsSortingFunction);
         var _loc2_:int = int(param1.length);
         var _loc3_:Vector.<MovieClip> = this.mNubClips;
         var _loc4_:Vector.<PieMenuButton> = this.mButtons;
         var _loc5_:Vector.<MovieClip> = this.mHitAreas;
         this.mPreviousOptionIndex = -1;
         var _loc6_:int = 0;
         this.buttonCount = 0;
         while(_loc6_ < _loc2_)
         {
            _loc7_ = _loc3_[_loc6_];
            _loc8_ = _loc4_[_loc6_];
            if(!(!_loc7_ || !_loc8_))
            {
               _loc9_ = new PieMenuButtonData();
               _loc10_ = new Point(_loc7_.x,_loc7_.y);
               _loc9_.Initialize(_loc10_,param1[_loc6_],_loc6_,_loc2_);
               if(!this.mbVisualizerOn && _loc7_.numChildren > 0)
               {
                  _loc7_.removeChildAt(0);
               }
               _loc7_.addChild(_loc8_);
               _loc9_.mbIsDebugMode = this.mbDebugMode;
               _loc8_.hitArea = _loc5_[_loc6_];
               _loc8_.hitArea.visible = this.mbVisualizerOn;
               _loc8_.Draw(_loc9_,{"isUpdate":true});
               _loc8_.visible = true;
               this.buttonCount += 1;
               if(!SystemUtils.UsingController)
               {
                  if(_loc8_.hitArea.hitTestPoint(stage.mouseX,stage.mouseY))
                  {
                     _loc8_.dispatchEvent(new MouseEvent(MouseEvent.ROLL_OVER));
                  }
               }
            }
            _loc6_++;
         }
      }
      
      protected function HideOptions() : void
      {
         var _loc1_:PieMenuButton = null;
         for each(_loc1_ in this.mButtons)
         {
            _loc1_.visible = false;
         }
         this.mcBackground.visible = false;
      }
      
      protected function OnQueuePress(event:MouseEvent) : void
      {
         var mouse:MouseEventEx = event as MouseEventEx;
         if(event.type != "middleMouseDown" && (!mouse || mouse.buttonIdx != MouseEventEx.MIDDLE_BUTTON))
         {
            return;
         }
         if(SystemUtils.UsingController)
         {
            return;
         }
         var button:PieMenuButton = event.currentTarget as PieMenuButton;
         if(event.currentTarget == this.mcWedgeHitArea)
         {
            if(this.mCloseMenuOnCenterClick)
            {
               return;
            }
            button = this.GetCurrentMouseOverButton();
         }
         if(!button || !button.visible)
         {
            return;
         }
         // The stage normally dismisses the menu on middle-down.
         event.stopImmediatePropagation();
         if(this.mbAnimatingOut || this.queueBusy || !button.enabled)
         {
            return;
         }
         var data:PieMenuButtonData = button.GetButtonData();
         if(data && data.data is InteractionMenuItem && !InteractionMenuItem(data.data).bDisabled)
         {
            this.QueueButton(button,data);
         }
      }

      private function QueueButton(button:PieMenuButton, data:PieMenuButtonData) : void
      {
         this.queueSelection = true;
         button.TooltipExt.Clear(true);
         dispatchEvent(PieMenuEvent.OptionSelected(data.data));
         this.queueSelection = false;
      }

      protected function OnPieMenuButtonClick(param1:PushButtonEvent) : void
      {
         var _loc7_:Object = null;
         if(this.mbAnimatingOut || this.queueBusy)
         {
            return;
         }
         var _loc2_:PieMenuButton = param1.currentTarget as PieMenuButton;
         this.mbIsPreviousMoreChoices = false;
         var _loc3_:PieMenuButtonData = _loc2_.GetButtonData();
         this.mSelectedButtonData = _loc3_;
         _loc2_.TooltipExt.Clear(true);
         var _loc4_:InteractionCategory = _loc3_.data as InteractionCategory;
         if(_loc4_)
         {
            if(_loc4_.IsMoreChoicesCategory())
            {
               _loc3_.globalPosition = new Point(this.mCurrentCategory.globalPosition.x,this.mCurrentCategory.globalPosition.y);
               if(_loc4_.LoopCategory)
               {
                  _loc7_ = _loc3_.data;
                  while(_loc4_.LoopCategory != _loc7_)
                  {
                     _loc3_ = this.mCategoryStack.pop();
                     _loc7_ = _loc3_.data;
                  }
                  this.mCurrentCategory = this.mCategoryStack.pop();
               }
               this.mbIsPreviousMoreChoices = true;
            }
            if(this.mCurrentCategory)
            {
               this.mCategoryStack.push(this.mCurrentCategory);
            }
            this.mCurrentCategory = _loc3_;
            dispatchEvent(PieMenuEvent.CategoryOpened(_loc3_.data));
            this.mbFireAnimateIn = true;
         }
         else
         {
            this.mbFireAnimateIn = false;
         }
         var _loc5_:String = this.mCurrentFrameLabel + PieMenuTunables.FRAME_LABEL_ANIMATE_OUT_POSTFIX;
         gotoAndPlay(_loc5_);
         this.mbAnimatingOut = true;
         var _loc6_:String = this.mCurrentFrameLabel + PieMenuTunables.FRAME_LABEL_ANIMATE_OUT_END_POSTFIX;
         MovieClipUtils.AddFrameScript(this,_loc6_,this.AnimateOutComplete);
         CommunicationManager.SendUIMessage("TMFocusPieSearch",param1);
      }
      
      protected function OnBackButtonClick(param1:PushButtonEvent) : void
      {
         this.GoBack();
         CommunicationManager.SendUIMessage("TMFocusPieSearch",param1);
      }
      
      public function GoBack() : void
      {
         var _loc2_:InteractionCategory = null;
         var _loc3_:InteractionCategory = null;
         var _loc1_:PieMenuButtonData = this.mCurrentCategory;
         if(_loc1_)
         {
            _loc2_ = _loc1_.data as InteractionCategory;
            if(_loc2_)
            {
               _loc3_ = _loc2_.RootCategory;
               if(_loc3_)
               {
                  while(_loc1_.data != _loc3_)
                  {
                     _loc1_ = this.mCategoryStack.pop();
                  }
               }
            }
         }
         this.mCurrentCategory = this.mCategoryStack.pop();
         if(!this.mCurrentCategory)
         {
            CommunicationManager.SendMessage("HidePieMenu",null);
            return;
         }
         this.HideOptions();
         this.Draw(this.mCurrentCategory,{"isUpdate":false});
         dispatchEvent(PieMenuEvent.CategoryOpened(this.mCurrentCategory.data));
      }
      
      protected function RepositionMenu(param1:Point) : void
      {
         if(!param1)
         {
            return;
         }
         var _loc2_:Point = this.parent.globalToLocal(param1).add(LayoutAPI.ScreenMargin);
         this.x = _loc2_.x;
         this.y = _loc2_.y;
      }
      
      protected function CalculateSizeAndPosition(param1:Array) : void
      {
         var _loc15_:Number = NaN;
         var _loc16_:Number = NaN;
         var _loc17_:Number = NaN;
         var _loc18_:Number = NaN;
         var _loc2_:int = int(param1.length);
         if(_loc2_ == 0)
         {
            return;
         }
         var _loc3_:Vector.<PieMenuButton> = this.mButtons;
         var _loc4_:PieMenuButton = _loc3_[0];
         var _loc5_:Rectangle = _loc4_.getRect(stage);
         var _loc6_:Number = _loc5_.left;
         var _loc7_:Number = _loc5_.top;
         var _loc8_:Number = _loc5_.right;
         var _loc9_:Number = _loc5_.bottom;
         var _loc10_:int = 1;
         while(_loc10_ < _loc2_)
         {
            _loc4_ = _loc3_[_loc10_];
            _loc5_ = _loc4_.getRect(stage);
            _loc15_ = _loc5_.left;
            _loc16_ = _loc5_.top;
            _loc17_ = _loc5_.right;
            _loc18_ = _loc5_.bottom;
            _loc6_ = Math.min(_loc15_,_loc6_);
            _loc8_ = Math.max(_loc17_,_loc8_);
            _loc7_ = Math.min(_loc16_,_loc7_);
            _loc9_ = Math.max(_loc18_,_loc9_);
            _loc10_++;
         }
         var _loc11_:Boolean = false;
         var _loc12_:Margin = PieMenuTunables.SCREEN_MARGIN;
         var _loc13_:Point = LayoutAPI.ScreenMargin;
         var _loc14_:Margin = new Margin();
         _loc14_.mTop = _loc13_.y + _loc12_.mTop;
         _loc14_.mBot = _loc13_.y + LayoutAPI.StageHeight - _loc12_.mBot;
         _loc14_.mLeft = _loc13_.x + _loc12_.mLeft;
         _loc14_.mRight = _loc13_.x + LayoutAPI.StageWidth - _loc12_.mRight;
         if(_loc6_ < _loc14_.mLeft)
         {
            this.x += _loc14_.mLeft - _loc6_;
            _loc11_ = true;
         }
         else if(_loc8_ > _loc14_.mRight)
         {
            this.x -= _loc8_ - _loc14_.mRight;
            _loc11_ = true;
         }
         if(_loc7_ < _loc14_.mTop)
         {
            this.y += _loc14_.mTop - _loc7_;
            _loc11_ = true;
         }
         else if(_loc9_ > _loc14_.mBot)
         {
            this.y -= _loc9_ - _loc14_.mBot;
            _loc11_ = true;
         }
         this.visible = true;
         this.mouseEnabled = this.mouseChildren = true;
         this.mCurrentCategory.globalPosition = localToGlobal(new Point(0,0)).subtract(LayoutAPI.ScreenMargin);
         if(_loc11_ && !this.mbIsPreviousMoreChoices)
         {
            Cursors.SetCursorPosition(this.x,this.y);
            addEventListener(Event.ENTER_FRAME,this.OnRepositionEnterFrame,false,0,true);
         }
         dispatchEvent(PieMenuEvent.MenuMoved());
      }
      
      protected function OnRepositionEnterFrame(param1:Event) : void
      {
         removeEventListener(Event.ENTER_FRAME,this.OnRepositionEnterFrame,false);
         if(!this.mCurrentCategory)
         {
            return;
         }
         var _loc2_:InteractionCategory = this.mCurrentCategory.data as InteractionCategory;
         if(_loc2_)
         {
            this.UpdateOptionButtons(_loc2_.items);
            if(this.mcBackButton.hitArea.hitTestPoint(stage.mouseX,stage.mouseY))
            {
               this.mcBackButton.dispatchEvent(new MouseEvent(MouseEvent.ROLL_OVER));
            }
         }
      }
      
      protected function OnMouseMoveOnHitArea(param1:MouseEvent) : void
      {
         var _loc8_:PieMenuButton = null;
         var _loc9_:int = 0;
         var _loc13_:Number = NaN;
         var _loc14_:Number = NaN;
         var _loc15_:Number = NaN;
         var _loc16_:Number = NaN;
         var _loc17_:MovieClip = null;
         var _loc18_:Point = null;
         var _loc19_:Number = NaN;
         var _loc20_:PieMenuButton = null;
         if(SystemUtils.UsingController)
         {
            return;
         }
         var _loc2_:Number = mouseX - LayoutAPI.ScreenMargin.x;
         var _loc3_:Number = mouseY - LayoutAPI.ScreenMargin.y;
         if(this.mCurrentFrameLabel != PieMenuTunables.GO_HERE_ONE_OPTION)
         {
            _loc13_ = _loc2_ - this.mcWedgeHitArea.x;
            _loc14_ = _loc3_ - this.mcWedgeHitArea.y;
            _loc15_ = _loc13_ * _loc13_ + _loc14_ * _loc14_;
            _loc16_ = PieMenuTunables.CLOSE_MENU_RADIUS;
            if(_loc15_ < _loc16_ * _loc16_)
            {
               this.OnMouseOutOnHitArea(null);
               this.mCloseMenuOnCenterClick = true;
               return;
            }
            this.mCloseMenuOnCenterClick = false;
         }
         var _loc4_:Point = new Point(_loc2_,_loc3_);
         var _loc5_:Vector.<MovieClip> = this.mNubClips;
         var _loc6_:Vector.<PieMenuButton> = this.mButtons;
         var _loc7_:Number = Number.MAX_VALUE;
         var _loc10_:int = int(_loc5_.length);
         var _loc11_:int = 0;
         while(_loc11_ < _loc10_)
         {
            _loc17_ = _loc5_[_loc11_];
            if(!_loc17_)
            {
               break;
            }
            _loc18_ = new Point(_loc17_.x,_loc17_.y);
            _loc19_ = Point.distance(_loc18_,_loc4_);
            if(_loc19_ < _loc7_)
            {
               _loc7_ = _loc19_;
               _loc8_ = _loc6_[_loc11_];
               _loc9_ = _loc11_;
            }
            _loc11_++;
         }
         var _loc12_:int = this.mPreviousOptionIndex;
         if(_loc8_)
         {
            if(_loc12_ >= 0 && _loc12_ != _loc9_)
            {
               _loc20_ = _loc6_[_loc12_];
               _loc20_.dispatchEvent(new MouseEvent(MouseEvent.ROLL_OUT,true,false,0,0,this.mcWedgeHitArea as InteractiveObject));
            }
            if(_loc12_ < 0 || _loc12_ != _loc9_)
            {
               _loc8_.dispatchEvent(new MouseEvent(MouseEvent.ROLL_OVER,true,false,0,0,this.mcWedgeHitArea as InteractiveObject));
            }
            this.mPreviousOptionIndex = _loc9_;
         }
      }
      
      protected function OnMouseOutOnHitArea(param1:MouseEvent) : void
      {
         var _loc2_:PieMenuButton = null;
         if(this.mPreviousOptionIndex >= 0)
         {
            _loc2_ = this.mButtons[this.mPreviousOptionIndex];
            _loc2_.dispatchEvent(new MouseEvent(MouseEvent.ROLL_OUT));
         }
         this.mPreviousOptionIndex = -1;
      }
      
      protected function OnMouseUpOnHitArea(param1:MouseEvent) : void
      {
         var _loc3_:PieMenuButton = null;
         if(this.mCloseMenuOnCenterClick)
         {
            dispatchEvent(PieMenuEvent.MenuCancelled());
            return;
         }
         var _loc2_:MouseEventEx = param1 as MouseEventEx;
         if(Boolean(_loc2_) && _loc2_.buttonIdx == MouseEventEx.RIGHT_BUTTON)
         {
            dispatchEvent(PieMenuEvent.MenuCancelled());
            return;
         }
         if(this.mPreviousOptionIndex >= 0)
         {
            _loc3_ = this.mButtons[this.mPreviousOptionIndex];
            _loc3_.dispatchEvent(new MouseEvent(MouseEvent.MOUSE_DOWN));
         }
      }
      
      protected function AnimateInComplete() : void
      {
         this.mbAnimatingIn = false;
         var _loc1_:String = this.mCurrentFrameLabel + PieMenuTunables.FRAME_LABEL_APPEAR_IN_END_POSTFIX;
         MovieClipUtils.AddFrameScript(this,_loc1_,null);
         if(SystemUtils.UsingController)
         {
            CommunicationManager.SendUIMessage("GamepadFocusPieMenu");
         }
      }
      
      protected function AnimateOutComplete() : void
      {
         this.mbAnimatingOut = false;
         this.HideOptions();
         var _loc1_:String = this.mCurrentFrameLabel + PieMenuTunables.FRAME_LABEL_ANIMATE_OUT_END_POSTFIX;
         MovieClipUtils.AddFrameScript(this,_loc1_,null);
         if(this.mbFireAnimateIn)
         {
            this.mbFireAnimateIn = false;
            this.Draw(this.mCurrentCategory,{"isUpdate":false});
         }
         else
         {
            dispatchEvent(PieMenuEvent.OptionSelected(this.mSelectedButtonData.data));
         }
         this.mSelectedButtonData = null;
      }
      
      public function GetButtons() : Vector.<PieMenuButton>
      {
         return this.mButtons;
      }
      
      public function GetCurrentMouseOverButton() : PieMenuButton
      {
         if(this.mPreviousOptionIndex < 0 || this.mPreviousOptionIndex >= this.mButtons.length)
         {
            return null;
         }
         return this.mButtons[this.mPreviousOptionIndex];
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame9() : *
      {
         stop();
      }
      
      internal function frame18() : *
      {
         stop();
      }
      
      internal function frame25() : *
      {
         stop();
      }
      
      internal function frame35() : *
      {
         stop();
      }
      
      internal function frame42() : *
      {
         stop();
      }
      
      internal function frame53() : *
      {
         stop();
      }
      
      internal function frame60() : *
      {
         stop();
      }
      
      internal function frame72() : *
      {
         stop();
      }
      
      internal function frame79() : *
      {
         stop();
      }
      
      internal function frame92() : *
      {
         stop();
      }
      
      internal function frame99() : *
      {
         stop();
      }
      
      internal function frame113() : *
      {
         stop();
      }
      
      internal function frame120() : *
      {
         stop();
      }
      
      internal function frame135() : *
      {
         stop();
      }
      
      internal function frame142() : *
      {
         stop();
      }
      
      internal function frame158() : *
      {
         stop();
      }
      
      internal function frame165() : *
      {
         stop();
      }
      
      internal function frame182() : *
      {
         stop();
      }
      
      internal function frame189() : *
      {
         stop();
      }
      
      internal function frame198() : *
      {
         stop();
      }
      
      internal function frame208() : *
      {
         stop();
      }
      
      internal function frame220() : *
      {
         stop();
      }
      
      internal function frame227() : *
      {
         stop();
      }
      
      internal function frame240() : *
      {
         stop();
      }
      
      internal function frame247() : *
      {
         stop();
      }
      
      internal function frame261() : *
      {
         stop();
      }
      
      internal function frame268() : *
      {
         stop();
      }
      
      internal function frame283() : *
      {
         stop();
      }
      
      internal function frame290() : *
      {
         stop();
      }
      
      internal function frame306() : *
      {
         stop();
      }
      
      internal function frame313() : *
      {
         stop();
      }
      
      internal function frame330() : *
      {
         stop();
      }
      
      internal function frame337() : *
      {
         stop();
      }
      
      public function TMSelectSingleOption(param1:Object) : void
      {
         if(!this.queueBusy && this.buttonCount == 1)
         {
            var _loc2_:* = this.mButtons[0];
            _loc2_ = _loc2_.GetButtonData();
            var _loc4_:InteractionCategory = _loc2_.data as InteractionCategory;
            if(!_loc4_)
            {
               this.mSelectedButtonData = _loc2_;
               var _loc5_:String = this.mCurrentFrameLabel + PieMenuTunables.FRAME_LABEL_ANIMATE_OUT_POSTFIX;
               gotoAndPlay(_loc5_);
               this.mbAnimatingOut = true;
               var _loc6_:String = this.mCurrentFrameLabel + PieMenuTunables.FRAME_LABEL_ANIMATE_OUT_END_POSTFIX;
               MovieClipUtils.AddFrameScript(this,_loc6_,this.AnimateOutComplete);
            }
         }
      }
   }
}

