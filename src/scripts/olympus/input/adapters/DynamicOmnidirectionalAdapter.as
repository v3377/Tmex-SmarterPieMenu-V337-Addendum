package olympus.input.adapters
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.geom.Point;
   import olympus.controls.EditTextField;
   import olympus.core.ExtendableComponent;
   import olympus.extensions.TooltipExtension;
   import olympus.gamepad.EnterParams;
   import olympus.gui.buttons.Button;
   import olympus.gui.sliders.Slider;
   import olympus.input.IInputFocusable;
   import scaleform.clik.controls.Button;
   import scaleform.clik.controls.TextInput;
   
   public class DynamicOmnidirectionalAdapter extends OmnidirectionalGroupAdapter
   {
      
      protected var mContainer:DisplayObjectContainer;
      
      protected var mExcludeList:Vector.<DisplayObject>;
      
      protected var mElementShouldBeAddedCheck:Function;
      
      protected var mVirtualKeyboardParams:Object;
      
      public function DynamicOmnidirectionalAdapter(param1:DisplayObjectContainer = null)
      {
         super();
         this.mContainer = param1;
         mElements = new Vector.<DisplayObject>();
         this.mExcludeList = new Vector.<DisplayObject>();
         this.mElementShouldBeAddedCheck = DefaultElementShouldBeAdded;
         this.UpdateElements();
      }
      
      public static function DefaultElementShouldBeAdded(param1:DisplayObject) : Boolean
      {
         return param1 is olympus.gui.buttons.Button || param1 is scaleform.clik.controls.Button || param1 is Slider || param1["mcControllerHighlight"] != null;
      }
      
      public function SetContainer(param1:DisplayObjectContainer) : DynamicOmnidirectionalAdapter
      {
         this.mContainer = param1;
         this.UpdateElements();
         return this;
      }
      
      public function GetContainer() : DisplayObjectContainer
      {
         return this.mContainer;
      }
      
      override public function Enter(param1:EnterParams = null) : IInputFocusable
      {
         this.UpdateElements();
         return super.Enter(param1);
      }
      
      override public function UpdateSliderScroll() : void
      {
         this.UpdateElements();
         super.UpdateSliderScroll();
      }
      
      override protected function Confirm() : DisplayObject
      {
         this.UpdateElements();
         return super.Confirm();
      }
      
      override public function AutoscrollSlider(param1:Slider, param2:Number = 0, param3:Boolean = false) : InputAdapter
      {
         this.ExcludeDisplayObject(param1);
         return super.AutoscrollSlider(param1,param2,param3);
      }
      
      public function ExcludeDisplayObject(param1:DisplayObject) : void
      {
         this.mExcludeList.push(param1);
      }
      
      public function set ElementShouldBeAddedCheck(param1:Function) : void
      {
         this.mElementShouldBeAddedCheck = param1;
      }
      
      public function get ElementShouldBeAddedCheck() : Function
      {
         return this.mElementShouldBeAddedCheck;
      }
      
      public function IncludeObjectsWithTooltips() : void
      {
         var oldCheck:Function = this.ElementShouldBeAddedCheck;
         this.ElementShouldBeAddedCheck = function(param1:DisplayObject):Boolean
         {
            var _loc3_:TooltipExtension = null;
            var _loc2_:ExtendableComponent = param1 as ExtendableComponent;
            if(_loc2_)
            {
               _loc3_ = _loc2_.GetExtension(TooltipExtension,false) as TooltipExtension;
               if(Boolean(_loc3_) && Boolean(_loc3_.Text))
               {
                  return true;
               }
            }
            return oldCheck(param1);
         };
      }
      
      protected function AddElementsRecursively(param1:DisplayObjectContainer) : void
      {
         var _loc3_:int = 0;
         var _loc4_:DisplayObject = null;
         var _loc5_:EditTextField = null;
         var _loc6_:TextInput = null;
         if(!param1)
         {
            return;
         }
         var _loc2_:int = param1.numChildren;
         if(_loc2_ != 0)
         {
            _loc3_ = 0;
            while(_loc3_ < _loc2_)
            {
               _loc4_ = param1.getChildAt(_loc3_);
               if(Boolean(_loc4_.visible) && Boolean(_loc4_.stage) && this.mExcludeList.indexOf(_loc4_) == -1)
               {
                  if(this.mElementShouldBeAddedCheck(_loc4_))
                  {
                     mElements.push(_loc4_);
                     if(this.mVirtualKeyboardParams)
                     {
                        _loc5_ = _loc4_ as EditTextField;
                        if(_loc5_)
                        {
                           if(!_loc5_.HasVirtualKeyboardParams())
                           {
                              _loc5_.SetVirtualKeyboardParamsObject(this.mVirtualKeyboardParams);
                           }
                        }
                        else
                        {
                           _loc6_ = _loc4_ as TextInput;
                           if((Boolean(_loc6_)) && !_loc6_.HasVirtualKeyboardParams())
                           {
                              _loc6_.SetVirtualKeyboardParamsObject(this.mVirtualKeyboardParams);
                           }
                        }
                     }
                  }
                  else if(_loc4_ is DisplayObjectContainer)
                  {
                     this.AddElementsRecursively(_loc4_ as DisplayObjectContainer);
                  }
               }
               _loc3_++;
            }
         }
      }
      
      public function UpdateElements(param1:Boolean = false, param2:Boolean = false) : void
      {
         var _loc5_:DisplayObject = null;
         var _loc6_:int = 0;
         var _loc7_:DisplayObject = null;
         if(param2)
         {
            mHighlightedIndex = -1;
         }
         var _loc3_:DisplayObject = GetHighlightedObject();
         mElements.length = 0;
         this.AddElementsRecursively(this.mContainer);
         var _loc4_:int = mElements.indexOf(_loc3_);
         if(_loc4_ == -1)
         {
            if(mHighlightedIndex >= mElements.length)
            {
               mHighlightedIndex = mElements.length - 1;
            }
            SetHighlightedIndex(mHighlightedIndex,true);
         }
         else if(mHighlightedIndex != _loc4_)
         {
            _loc5_ = GetHighlightedObject();
            _loc6_ = mHighlightedIndex;
            mHighlightedIndex = _loc4_;
            _loc7_ = GetHighlightedObject();
            if(_loc6_ != _loc4_ || _loc5_ != _loc7_)
            {
               SetHighlightedIndex(_loc4_,true);
            }
         }
      }
      
      override public function HighlightDirectionAnalog(param1:Number, param2:Number) : void
      {
         this.UpdateElements();
         super.HighlightDirectionAnalog(param1,param2);
      }
      
      override public function SetHighlightedObject(param1:DisplayObject, param2:Boolean = false) : void
      {
         this.UpdateElements();
         super.SetHighlightedObject(param1,param2);
      }
      
      override public function HighlightClosestToPoint(param1:Point, param2:Boolean = false) : Boolean
      {
         this.UpdateElements();
         return super.HighlightClosestToPoint(param1,param2);
      }
      
      public function Count() : int
      {
         this.UpdateElements();
         return GetLength();
      }
      
      public function SetupDefaultVirtualKeyboardParams(param1:Function = null, param2:String = "Default") : void
      {
         this.mVirtualKeyboardParams = {
            "callback":param1,
            "keyboardType":param2
         };
      }
   }
}

