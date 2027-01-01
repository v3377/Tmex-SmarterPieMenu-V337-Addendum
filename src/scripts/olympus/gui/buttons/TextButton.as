package olympus.gui.buttons
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.text.TextField;
   import olympus.utils.TextUtils;
   
   public class TextButton extends Button
   {
      
      public var mcButton:MovieClip;
      
      public var mcTextField:MovieClip;
      
      protected var mMinFontSize:int = 10;
      
      public function TextButton()
      {
         super();
      }
      
      public function get ButtonTextField() : TextField
      {
         return this.mcTextField.textField as TextField;
      }
      
      public function get htmlText() : String
      {
         return this.mcTextField.textField.htmlText;
      }
      
      public function set htmlText(param1:String) : void
      {
         if(scaleX != 1 || scaleY != 1)
         {
            this.CounterScale();
         }
         var _loc2_:TextField = this.ButtonTextField;
         TextUtils.ResizeTextToFit(_loc2_,param1,_loc2_.width,_loc2_.height,this.mMinFontSize,true,true);
      }
      
      public function set MinFontSize(param1:int) : void
      {
         this.mMinFontSize = param1;
      }
      
      override public function set width(param1:Number) : void
      {
         super.width = param1;
         this.scaleX = scaleX;
      }
      
      override public function set height(param1:Number) : void
      {
         super.height = param1;
         this.scaleY = scaleY;
      }
      
      override public function set scaleX(param1:Number) : void
      {
         super.scaleX = param1;
         if(param1 != 1)
         {
            this.CounterScale();
         }
      }
      
      override public function set scaleY(param1:Number) : void
      {
         super.scaleY = param1;
         if(param1 != 1)
         {
            this.CounterScale();
         }
      }
      
      override public function SetState(param1:String) : void
      {
         var _loc4_:MovieClip = null;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:TextField = null;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc12_:MovieClip = null;
         var _loc13_:TextField = null;
         var _loc2_:MovieClip = this.mcButton;
         if(_loc2_)
         {
            _loc4_ = _loc2_.mcBg ? _loc2_.mcBg : _loc2_;
            _loc5_ = _loc4_.scaleX;
            _loc6_ = _loc4_.scaleY;
         }
         if(this.mcTextField)
         {
            _loc7_ = this.mcTextField.textField;
            _loc8_ = _loc7_.x;
            _loc9_ = _loc7_.y;
            _loc10_ = _loc7_.scaleX;
            _loc11_ = _loc7_.scaleY;
         }
         super.SetState(param1);
         var _loc3_:MovieClip = this.mcButton;
         if(_loc3_)
         {
            _loc12_ = _loc3_.mcBg ? _loc3_.mcBg : _loc3_;
            _loc12_.scaleX = _loc5_;
            _loc12_.scaleY = _loc6_;
         }
         if(this.mcTextField)
         {
            _loc13_ = this.mcTextField.textField;
            _loc13_.x = _loc8_;
            _loc13_.y = _loc9_;
            _loc13_.scaleX = _loc10_;
            _loc13_.scaleY = _loc11_;
         }
      }
      
      override protected function ConfigUI() : void
      {
         super.ConfigUI();
         this.CounterScale();
      }
      
      protected function CounterScale() : void
      {
         var _loc1_:MovieClip = null;
         var _loc3_:MovieClip = null;
         var _loc4_:TextField = null;
         var _loc8_:Number = NaN;
         var _loc11_:MovieClip = null;
         _loc1_ = this.mcButton;
         var _loc2_:Sprite = mcHitArea;
         _loc3_ = this.mcTextField;
         _loc4_ = _loc3_.textField;
         var _loc5_:Number = this.scaleX;
         var _loc6_:Number = this.scaleY;
         var _loc7_:Number = _loc1_ ? _loc1_.x : 0;
         _loc8_ = _loc1_ ? _loc1_.y : 0;
         var _loc9_:Number = _loc3_.x + _loc4_.x - _loc7_;
         var _loc10_:Number = _loc3_.y + _loc4_.y - _loc8_;
         if(_loc1_)
         {
            _loc11_ = _loc1_.mcBg ? _loc1_.mcBg : _loc1_;
            _loc11_.scaleX *= _loc5_;
            _loc11_.scaleY *= _loc6_;
         }
         if(_loc2_)
         {
            _loc2_.scaleX *= _loc5_;
            _loc2_.scaleY *= _loc6_;
         }
         _loc4_.width *= _loc5_;
         _loc4_.height *= _loc6_;
         _loc4_.x = _loc7_ + _loc9_ * _loc5_ - _loc3_.x;
         _loc4_.y = _loc8_ + _loc10_ * _loc6_ - _loc3_.y;
         this.scaleX = this.scaleY = 1;
      }
   }
}

