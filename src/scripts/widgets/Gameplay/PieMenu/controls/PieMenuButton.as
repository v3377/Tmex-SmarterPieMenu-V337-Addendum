package widgets.Gameplay.PieMenu.controls
{
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import gamedata.Gameplay.InteractionMenu.InteractionCategory;
   import gamedata.Gameplay.InteractionMenu.InteractionMenuItem;
   import gamedata.Gameplay.InteractionMenu.definitions.MoodOverride;
   import gamedata.Gameplay.PieMenu.PieMenuButtonData;
   import gamedata.Gameplay.shared.GameplayStateData;
   import gamedata.Gameplay.shared.definitions.MoodStaticData;
   import gamedata.shared.ResourceKey;
   import olympus.controls.IconComponent;
   import olympus.core.Ticker;
   import olympus.events.TickerEvent;
   import olympus.gui.buttons.Button;
   import olympus.localization.KeysGP;
   import olympus.motion.Tween;
   import olympus.utils.Clamp;
   import olympus.utils.ImageUtils;
   import widgets.Gameplay.PieMenu.constants.PieMenuTunables;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol58")]
   public class PieMenuButton extends Button
   {
      
      public var mcBackground:MovieClip;
      
      public var txtLabel:TextField;
      
      public var mcMoodCap:MovieClip;
      
      public var mcCategoryIcon:IconComponent;
      
      protected var mButtonData:PieMenuButtonData;
      
      protected var mMoodFrameLabel:String;
      
      protected var mIconsContainer:DisplayObjectContainer = new Sprite();
      
      protected var mImageLoader:Class;
      
      protected var mLoadedIcons:Vector.<IconComponent> = new Vector.<IconComponent>();
      
      protected var mMouseRollOverTween:Tween;
      
      protected var mMouseRollOutTween:Tween;
      
      protected var mbShouldRollOut:Boolean;
      
      protected var mbShouldRollOver:Boolean;
      
      public function PieMenuButton(param1:Class = null)
      {
         addFrameScript(0,this.frame1,9,this.frame10,19,this.frame20,29,this.frame30,41,this.frame42,51,this.frame52,63,this.frame64);
         super();
         this.mImageLoader = param1;
         mAudioExtension.ElementName = "PieMenuButton";
      }
      
      protected static function IsRightButton(param1:Point) : Boolean
      {
         if(param1.x > 0)
         {
            return true;
         }
         return false;
      }
      
      protected static function IsLeftButton(param1:Point) : Boolean
      {
         if(param1.x < 0)
         {
            return true;
         }
         return false;
      }
      
      protected static function IsTopButton(param1:Point) : Boolean
      {
         if(param1.y < 0)
         {
            return true;
         }
         return false;
      }
      
      protected static function IsBottomButton(param1:Point) : Boolean
      {
         if(param1.y > 0)
         {
            return true;
         }
         return false;
      }
      
      override protected function ConfigUI() : void
      {
         super.ConfigUI();
         this.addChild(this.mIconsContainer);
      }
      
      override protected function OnRemovedFromStage(param1:Event) : void
      {
         super.OnRemovedFromStage(param1);
         Ticker.Remove(this);
      }
      
      override public function Draw(param1:Object, param2:Object = null) : void
      {
         var _loc4_:PieMenuButtonData = null;
         var _loc6_:String = null;
         var _loc7_:String = null;
         var _loc9_:String = null;
         var _loc10_:IconComponent = null;
         var _loc13_:ResourceKey = null;
         var _loc14_:Array = null;
         var _loc15_:String = null;
         var _loc16_:String = null;
         var _loc17_:MoodOverride = null;
         var _loc18_:String = null;
         var _loc19_:InteractionMenuItem = null;
         var _loc20_:String = null;
         var _loc21_:MoodStaticData = null;
         super.Draw(param1,param2);
         this.mButtonData = param1 as PieMenuButtonData;
         if(!param1 || !this.mcCategoryIcon || !this.mcMoodCap || !this.mcBackground || !this.mButtonData)
         {
            return;
         }
         Tween.StopAllTweens(this,false);
         this.scaleX = 1;
         this.scaleY = 1;
         this.mMoodFrameLabel = "";
         var _loc3_:Array = new Array();
         _loc4_ = this.mButtonData;
         var _loc5_:InteractionCategory = _loc4_.data as InteractionCategory;
         var _loc8_:Boolean = false;
         _loc10_ = this.mcCategoryIcon;
         _loc10_.visible = false;
         var _loc11_:Boolean = true;
         if(_loc5_)
         {
            _loc6_ = _loc5_.DetermineDisabledText();
            _loc13_ = _loc5_.CategoryInfo.icon;
            if(_loc13_)
            {
               _loc10_.visible = true;
               _loc10_.LoadImage(_loc13_.instance);
            }
            _loc14_ = _loc5_.CategoryInfo.mood_overrides;
            _loc15_ = GameplayStateData.CurrentMood.mood_key;
            for each(_loc17_ in _loc14_)
            {
               if(_loc17_.mood_id == _loc15_)
               {
                  _loc16_ = _loc17_.name_override.toString();
                  _loc7_ = _loc17_.tooltip ? _loc17_.tooltip.toString(GameplayStateData.ActiveSimToken) : "";
                  this.mMoodFrameLabel = MoodStaticData.GetMoodByKey(_loc15_).GetPortraitFrame(GameplayStateData.CurrentMood.mood_intensity);
               }
            }
            _loc5_.displayText.ClearCachedString();
            _loc18_ = _loc16_ ? _loc16_ : _loc5_.displayText.toString();
            _loc9_ = KeysGP.PIE_MENU_CATEGORY.toString(_loc18_,KeysGP.PIE_MENU_CATEGORY_MARKER.toString());
            _loc8_ = _loc5_.IsMoreChoicesCategory();
            _loc11_ = _loc5_.IsMoreChoicesCategory() || _loc6_.toString() == "";
         }
         else
         {
            _loc19_ = _loc4_.data as InteractionMenuItem;
            _loc6_ = _loc19_.disabled_text.toString();
            _loc20_ = _loc19_.mood;
            if(_loc20_)
            {
               _loc21_ = MoodStaticData.GetMoodByKey(_loc20_);
               this.mMoodFrameLabel = _loc21_.GetPortraitFrame(_loc19_.mood_intensity);
            }
            _loc9_ = _loc19_.loc_string.toString();
            _loc7_ = _loc19_.success_tooltip ? _loc19_.success_tooltip.toString() : null;
            _loc3_ = _loc19_.icon_infos;
            _loc11_ = _loc6_.toString() == "";
         }
         var _loc12_:Boolean = param2["isUpdate"] as Boolean;
         if(!_loc11_)
         {
            this.enabled = false;
         }
         else if(_loc12_)
         {
            this.enabled = true;
            this.SetState("out");
         }
         mAudioExtension.DispatchShow();
         if(_loc4_.mbIsDebugMode && Boolean(_loc19_))
         {
            _loc9_ += "(Score: " + _loc19_.score + ", Chance: " + _loc19_.mNormalizedScore.toFixed(2) + "%)";
         }
         this.LoadIcons(_loc3_);
         this.SetLabel(_loc9_);
         this.RefreshLayout(_loc4_,_loc3_.length,_loc8_);
         TooltipExt.Text = _loc6_ != "" ? _loc6_ : _loc7_;
      }
      
      protected function LoadIcons(param1:Array) : void
      {
         var _loc4_:Vector.<IconComponent> = null;
         var _loc8_:Number = NaN;
         var _loc9_:IconComponent = null;
         var _loc10_:IconComponent = null;
         var _loc11_:IconComponent = null;
         var _loc2_:DisplayObjectContainer = this.mIconsContainer;
         var _loc3_:int = int(param1.length);
         _loc4_ = this.mLoadedIcons;
         var _loc5_:int = int(_loc4_.length);
         var _loc6_:int = _loc3_ - _loc5_;
         var _loc7_:int = 0;
         if(_loc6_ > 0)
         {
            _loc8_ = PieMenuTunables.OPTION_ICON_SIZE + PieMenuTunables.OPTION_ICON_PADDING;
            _loc7_ = 0;
            while(_loc7_ < _loc6_)
            {
               _loc9_ = new this.mImageLoader();
               _loc4_.push(_loc9_);
               _loc9_.width = PieMenuTunables.OPTION_ICON_SIZE;
               _loc9_.height = PieMenuTunables.OPTION_ICON_SIZE;
               _loc2_.addChild(_loc9_);
               _loc7_++;
            }
         }
         else if(_loc6_ < 0)
         {
            _loc6_ = -_loc6_;
            _loc7_ = 0;
            while(_loc7_ < _loc6_)
            {
               _loc10_ = _loc4_.pop();
               _loc2_.removeChild(_loc10_);
               _loc10_ = null;
               _loc7_++;
            }
         }
         _loc7_ = 0;
         while(_loc7_ < _loc3_)
         {
            _loc11_ = _loc4_[_loc7_];
            _loc11_.y = -PieMenuTunables.OPTION_ICON_SIZE * 0.5;
            _loc11_.x = _loc7_ * _loc8_;
            ImageUtils.LoadFromIconInfo(_loc11_,param1[_loc7_]);
            _loc7_++;
         }
      }
      
      protected function SetLabel(param1:String) : void
      {
         this.txtLabel.autoSize = TextFieldAutoSize.CENTER;
         this.txtLabel.htmlText = param1;
      }
      
      protected function RefreshLayout(param1:PieMenuButtonData, param2:int, param3:Boolean) : void
      {
         var _loc7_:Boolean = false;
         var _loc9_:Boolean = false;
         var _loc11_:Number = NaN;
         var _loc13_:Number = NaN;
         var _loc17_:int = 0;
         var _loc18_:Number = NaN;
         var _loc19_:Number = NaN;
         var _loc25_:Rectangle = null;
         var _loc26_:Number = NaN;
         var _loc27_:Number = NaN;
         var _loc4_:Sprite = this.hitArea;
         var _loc5_:MovieClip = this.mcBackground;
         var _loc6_:Point = param1.nubPosition;
         if(!_loc4_ || !_loc5_ || !this.mcMoodCap || !this.mcCategoryIcon || !this.txtLabel)
         {
            return;
         }
         _loc7_ = IsRightButton(_loc6_);
         var _loc8_:Boolean = !_loc7_ && IsLeftButton(_loc6_);
         _loc9_ = IsTopButton(_loc6_);
         var _loc10_:Boolean = !_loc9_ && IsBottomButton(_loc6_);
         _loc11_ = this.txtLabel.width;
         _loc11_ = _loc11_ + PieMenuTunables.OPTION_TEXT_PADDING * 2;
         var _loc12_:MovieClip = this.mcMoodCap;
         _loc12_.visible = false;
         if(this.mMoodFrameLabel)
         {
            _loc12_.gotoAndPlay(this.mMoodFrameLabel);
            _loc12_.visible = true;
            _loc11_ += _loc12_.width + PieMenuTunables.OPTION_MOODCAP_PADDING;
         }
         if(this.mcCategoryIcon.visible)
         {
            _loc11_ += PieMenuTunables.CATEGORY_ICON_SIZE * 0.5;
         }
         _loc13_ = PieMenuTunables.OPTION_ICON_SIZE + PieMenuTunables.OPTION_ICON_PADDING;
         var _loc14_:Number = param2 * _loc13_;
         _loc11_ += _loc14_;
         var _loc15_:Number = _loc11_ * 0.5;
         var _loc16_:Number = 0;
         if(_loc12_.visible)
         {
            _loc16_ += _loc12_.width + PieMenuTunables.OPTION_MOODCAP_PADDING;
         }
         if(this.mcCategoryIcon.visible)
         {
            _loc16_ += PieMenuTunables.CATEGORY_ICON_SIZE * 0.5;
         }
         _loc16_ += PieMenuTunables.OPTION_TEXT_PADDING;
         this.mIconsContainer.x = _loc16_;
         _loc16_ += _loc14_;
         this.txtLabel.x = _loc16_;
         _loc17_ = Clamp.Int(param1.count,0,PieMenuTunables.OPTION_HIT_AREA_BUFFER_WIDTH.length - 1);
         _loc18_ = Number(PieMenuTunables.OPTION_HIT_AREA_BUFFER_WIDTH[_loc17_]);
         _loc19_ = _loc11_ + _loc18_;
         var _loc20_:Number = _loc19_ * 0.5;
         _loc4_.width = _loc19_;
         var _loc21_:Number = 0;
         var _loc22_:Number = 0;
         var _loc23_:Number = this.mcBackground.height;
         var _loc24_:Number = PieMenuTunables.OPTION_ROLL_OVER_SCALE;
         if(_loc8_)
         {
            _loc21_ = -_loc11_;
            _loc22_ = 0;
            _loc4_.x = _loc6_.x - _loc20_;
            _loc4_.y = _loc6_.y;
         }
         else if(_loc7_)
         {
            _loc21_ = 0;
            _loc22_ = 0;
            _loc4_.x = _loc6_.x + _loc20_;
            _loc4_.y = _loc6_.y;
         }
         else if(_loc9_)
         {
            _loc21_ = -_loc15_;
            _loc22_ = -(_loc23_ * 0.5);
            _loc4_.x = _loc6_.x;
            _loc4_.y = _loc6_.y - _loc23_ * 0.5;
         }
         else if(_loc10_)
         {
            _loc21_ = -_loc15_;
            _loc22_ = _loc23_ * 0.5;
            _loc4_.x = _loc6_.x;
            _loc4_.y = _loc6_.y + _loc23_ * 0.5;
         }
         else
         {
            _loc21_ = -_loc15_;
            _loc22_ = 0;
            _loc4_.x = 0;
            _loc4_.y = 0;
         }
         if(!this.IsButtonAnimating())
         {
            this.x = _loc21_;
            this.y = _loc22_;
         }
         _loc11_ += PieMenuTunables.OPTION_DROP_SHADOW * 2;
         _loc5_.mcBkg.width = _loc11_;
         if(!param3)
         {
            _loc25_ = this.getBounds(this);
            _loc26_ = _loc25_.left + _loc25_.width * 0.5;
            _loc27_ = _loc25_.top + _loc25_.height * 0.5;
            param1.globalPosition = this.localToGlobal(new Point(_loc26_,_loc27_));
         }
      }
      
      override protected function OnMouseRollOver(param1:MouseEvent) : void
      {
         this.mbShouldRollOut = false;
         this.mbShouldRollOver = true;
         Ticker.Remove(this);
         Ticker.Add(this,1,this.OnRollOverTickerComplete);
      }
      
      override protected function OnMouseRollOut(param1:MouseEvent) : void
      {
         this.mbShouldRollOut = true;
         this.mbShouldRollOver = false;
         Ticker.Remove(this);
         Ticker.Add(this,1,this.OnRollOutTickerComplete);
      }
      
      protected function OnRollOutTickerComplete(param1:TickerEvent) : void
      {
         if(this.mbShouldRollOut && Boolean(stage))
         {
            this.OnButtonRollOut();
         }
      }
      
      protected function OnRollOverTickerComplete(param1:TickerEvent) : void
      {
         if(this.mbShouldRollOver && Boolean(stage))
         {
            this.OnButtonRollOver();
         }
      }
      
      protected function OnButtonRollOver() : void
      {
         var _loc1_:MouseEvent = new MouseEvent(MouseEvent.ROLL_OVER);
         if(mState == "over" || mState == "disabled" || mState == "disabledOver")
         {
            TooltipExt.SendTooltipEvent(_loc1_);
         }
         if(mState == "over")
         {
            return;
         }
         super.OnMouseRollOver(_loc1_);
         if(mState == "disabled" || mState == "disabledOver")
         {
            return;
         }
         Tween.StopAllTweens(this,false);
         var _loc2_:Rectangle = new Rectangle(this.x - PieMenuTunables.OPTION_DROP_SHADOW,-this.mcBackground.height * 0.5,this.mcBackground.width,this.mcBackground.height);
         this.mMouseRollOverTween = Tween.AnimateClip(0,PieMenuTunables.OPTION_MOUSE_OVER_TWEEN_PARAMS,this,_loc2_,new Point(0.5,0.5));
      }
      
      protected function OnButtonRollOut() : void
      {
         super.OnMouseRollOut(new MouseEvent(MouseEvent.ROLL_OUT));
         if(mState == "disabled" || mState == "disabledOver")
         {
            return;
         }
         Tween.StopAllTweens(this,false);
         var _loc1_:Rectangle = new Rectangle(this.x - PieMenuTunables.OPTION_DROP_SHADOW,-this.mcBackground.height * 0.5,this.mcBackground.width,this.mcBackground.height);
         this.mMouseRollOverTween = Tween.AnimateClip(0,PieMenuTunables.OPTION_MOUSE_OUT_TWEEN_PARAMS,this,_loc1_,new Point(0.5,0.5));
      }
      
      override public function SetState(param1:String) : void
      {
         super.SetState(param1);
         this.Draw(this.mButtonData,{"isUpdate":false});
      }
      
      public function RefreshStatePrefix() : void
      {
         HandleUsingControllerToggled();
      }
      
      public function GetButtonData() : PieMenuButtonData
      {
         return this.mButtonData;
      }
      
      protected function IsButtonAnimating() : Boolean
      {
         if(Boolean(this.mMouseRollOverTween) && Boolean(this.mMouseRollOverTween.IsActive()) || Boolean(this.mMouseRollOutTween) && Boolean(this.mMouseRollOutTween.IsActive()))
         {
            return true;
         }
         return false;
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame10() : *
      {
         stop();
      }
      
      internal function frame20() : *
      {
         stop();
      }
      
      internal function frame30() : *
      {
         stop();
      }
      
      internal function frame42() : *
      {
         stop();
      }
      
      internal function frame52() : *
      {
         stop();
      }
      
      internal function frame64() : *
      {
         stop();
      }
   }
}

