package olympus.input.helpers
{
   import flash.display.DisplayObject;
   import flash.geom.Rectangle;
   import olympus.gui.sliders.Slider;
   import olympus.input.adapters.InputAdapter;
   import olympus.input.adapters.InputAdapterHighlightEvent;
   
   public class SliderHelper
   {
      
      protected var mAdapter:InputAdapter;
      
      protected var mSlider:Slider;
      
      protected var mMargin:Number;
      
      protected var mbAnimate:Boolean;
      
      protected var mbCenterHighlight:Boolean;
      
      public function SliderHelper(param1:InputAdapter)
      {
         super();
         this.mAdapter = param1;
         this.mAdapter.OnHighlightChangeCall(this.OnHighlight);
      }
      
      public function SetSliderAndMargin(param1:Slider, param2:Number) : void
      {
         this.mSlider = param1;
         this.mMargin = param2;
      }
      
      public function SetAnimated(param1:Boolean) : void
      {
         this.mbAnimate = param1;
      }
      
      public function SetCenterHighlight(param1:Boolean) : void
      {
         this.mbCenterHighlight = param1;
      }
      
      public function UnregisterCallbacks() : void
      {
         this.mAdapter.RemoveHighlightChangeCall(this.OnHighlight);
      }
      
      protected function OnHighlight(param1:InputAdapterHighlightEvent) : void
      {
         if(!this.mSlider)
         {
            return;
         }
         var _loc2_:DisplayObject = this.mAdapter.GetHighlightedObject();
         if(_loc2_)
         {
            this.ScrollToDisplayObject(_loc2_);
         }
      }
      
      public function ScrollToDisplayObject(param1:DisplayObject, param2:Boolean = true) : void
      {
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         if(!param1 || !this.mSlider)
         {
            return;
         }
         var _loc3_:Rectangle = param1.getBounds(this.mSlider.stage);
         var _loc4_:Rectangle = this.mSlider.getBounds(this.mSlider.stage);
         if(this.mbCenterHighlight)
         {
            this.mSlider.SetCurrentValue(_loc3_.top - _loc4_.top - _loc4_.height / 2 + _loc3_.height / 2,this.mbAnimate,false);
         }
         else
         {
            _loc5_ = this.GetBottomMargin();
            _loc6_ = this.GetTopMargin();
            if(_loc3_.height > _loc4_.height)
            {
               if(param2)
               {
                  this.mSlider.SetCurrentValue(_loc3_.bottom - _loc4_.bottom + _loc5_,this.mbAnimate,false);
               }
               else
               {
                  this.mSlider.SetCurrentValue(_loc3_.top - _loc4_.top - _loc6_,this.mbAnimate,false);
               }
            }
            else if(_loc3_.bottom + _loc5_ > _loc4_.bottom)
            {
               this.mSlider.SetCurrentValue(_loc3_.bottom - _loc4_.bottom + _loc5_,this.mbAnimate,false);
            }
            else if(_loc3_.top - _loc6_ < _loc4_.top)
            {
               this.mSlider.SetCurrentValue(_loc3_.top - _loc4_.top - _loc6_,this.mbAnimate,false);
            }
         }
      }
      
      public function ScrollToTop() : void
      {
         if(!this.mSlider)
         {
            return;
         }
         this.mSlider.SetCurrentValue(this.mSlider.MinValue,this.mbAnimate);
      }
      
      public function ScrollToBottom() : void
      {
         if(!this.mSlider)
         {
            return;
         }
         this.mSlider.SetCurrentValue(this.mSlider.MaxValue,this.mbAnimate);
      }
      
      protected function GetBottomMargin() : Number
      {
         return this.mMargin;
      }
      
      protected function GetTopMargin() : Number
      {
         return this.mMargin;
      }
   }
}

