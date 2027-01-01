package widgets.Gameplay.PieMenu.controls
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import gamedata.Gameplay.InteractionMenu.InteractionCategory;
   import gamedata.Gameplay.InteractionMenu.InteractionMenuItem;
   import gamedata.Gameplay.PieMenu.PieMenuButtonData;
   import olympus.gui.buttons.Button;
   import olympus.localization.KeysGP;
   import olympus.motion.Tween;
   import olympus.utils.TextUtils;
   import widgets.Gameplay.PieMenu.constants.PieMenuTunables;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol79")]
   public class BackButton extends Button
   {
      
      public var mcBackground:MovieClip;
      
      public var txtOption:TextField;
      
      public var mcBackArrow:Sprite;
      
      protected var mButtonData:PieMenuButtonData;
      
      protected var mMouseRollOverTween:Tween;
      
      protected var mMouseRollOutTween:Tween;
      
      public function BackButton()
      {
         addFrameScript(0,this.frame1,9,this.frame10,19,this.frame20,29,this.frame30,41,this.frame42,51,this.frame52,63,this.frame64);
         super();
      }
      
      override protected function ConfigUI() : void
      {
         super.ConfigUI();
         this.txtOption.autoSize = TextFieldAutoSize.CENTER;
         this.mMouseRollOverTween = Tween.CreateFromParams(PieMenuTunables.OPTION_MOUSE_OVER_TWEEN_PARAMS,this);
         this.mMouseRollOutTween = Tween.CreateFromParams(PieMenuTunables.OPTION_MOUSE_OUT_TWEEN_PARAMS,this);
      }
      
      override public function Draw(param1:Object, param2:Object = null) : void
      {
         var _loc3_:String = null;
         var _loc11_:InteractionMenuItem = null;
         super.Draw(param1,param2);
         if(!param1)
         {
            return;
         }
         this.mButtonData = param1 as PieMenuButtonData;
         var _loc4_:PieMenuButtonData = this.mButtonData;
         var _loc5_:InteractionCategory = _loc4_.data as InteractionCategory;
         if(_loc5_)
         {
            if(_loc5_.RootCategory)
            {
               _loc5_ = _loc5_.RootCategory;
            }
            _loc3_ = KeysGP.PIE_MENU_CATEGORY.toString(_loc5_.displayText.toString(),KeysGP.PIE_MENU_CATEGORY_MARKER.toString());
         }
         else
         {
            _loc11_ = _loc4_.data as InteractionMenuItem;
            _loc3_ = _loc11_.loc_string.toString();
         }
         var _loc6_:TextField = this.txtOption;
         var _loc7_:Sprite = this.mcBackArrow;
         _loc6_.autoSize = TextFieldAutoSize.CENTER;
         _loc6_.htmlText = _loc3_;
         var _loc8_:Number = _loc6_.width;
         if(_loc8_ > PieMenuTunables.OPTION_MAX_LENGTH)
         {
            _loc8_ = PieMenuTunables.OPTION_MAX_LENGTH;
            TextUtils.ResizeTextToFit(_loc6_,_loc3_,_loc8_);
         }
         _loc8_ += _loc7_.width;
         var _loc9_:Number = PieMenuTunables.OPTION_TEXT_PADDING * 0.5;
         _loc8_ += PieMenuTunables.OPTION_TEXT_PADDING;
         var _loc10_:Number = _loc8_ * 0.5;
         _loc6_.x = -_loc10_ + _loc9_ + _loc7_.width;
         this.mcBackground.x = -_loc10_;
         _loc7_.x = -_loc10_;
         _loc8_ += PieMenuTunables.OPTION_DROP_SHADOW * 2;
         this.mcBackground.mcBkg.width = _loc8_;
         mcHitArea.width = _loc8_;
      }
      
      override public function SetState(param1:String) : void
      {
         super.SetState(param1);
         this.Draw(this.mButtonData,{"isUpdate":false});
      }
      
      public function GetOriginalSize() : Number
      {
         if(mState == "up")
         {
            return this.width;
         }
         return this.width / PieMenuTunables.OPTION_ROLL_OVER_SCALE;
      }
      
      protected function StopAllTweens() : void
      {
         if(Boolean(this.mMouseRollOutTween) && this.mMouseRollOutTween.IsActive())
         {
            this.mMouseRollOutTween.Stop();
         }
         if(Boolean(this.mMouseRollOverTween) && this.mMouseRollOverTween.IsActive())
         {
            this.mMouseRollOverTween.Stop();
         }
      }
      
      override protected function OnMouseRollOver(param1:MouseEvent) : void
      {
         super.OnMouseRollOver(param1);
         this.StopAllTweens();
         this.mMouseRollOverTween.Start({
            "scaleX":1,
            "scaleY":1
         });
      }
      
      override protected function OnMouseRollOut(param1:MouseEvent) : void
      {
         super.OnMouseRollOut(param1);
         this.StopAllTweens();
         var _loc2_:Number = PieMenuTunables.OPTION_ROLL_OVER_SCALE;
         this.mMouseRollOutTween.Start({
            "scaleX":_loc2_,
            "scaleY":_loc2_
         });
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

