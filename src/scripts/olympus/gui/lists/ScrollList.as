package olympus.gui.lists
{
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import olympus.controllers.SliderScrollerController;
   import olympus.controls.GUIComponent;
   import olympus.core.widget.Margin;
   import olympus.events.DataFeedEvent;
   import olympus.events.GridEvent;
   import olympus.extensions.MouseWheelExtension;
   import olympus.gui.sliders.Slider;
   import olympus.interfaces.IAnimation;
   import olympus.interfaces.IDataFeed;
   import olympus.interfaces.IGridLayout;
   import olympus.interfaces.IView;
   import olympus.layout.GridLayout;
   import olympus.motion.TweenParams;
   import olympus.views.GridView;
   import olympus.views.ScrollerView;
   
   public class ScrollList extends GUIComponent
   {
      
      public var mScrollerView:ScrollerView;
      
      public var mSlider:Slider;
      
      public var mcBackground:MovieClip;
      
      protected var mSliderScrollerController:SliderScrollerController;
      
      protected var mGridView:GridView;
      
      public var mGridLayout:IGridLayout;
      
      protected var mScrollerViewMargin:Margin = new Margin(0);
      
      protected var mScrollerAmount:Number = 10;
      
      public function ScrollList()
      {
         super();
      }
      
      public function InitializeScrollList(param1:IDataFeed, param2:Class, param3:Margin = null, param4:Margin = null, param5:IGridLayout = null, param6:Boolean = false) : void
      {
         if(param3 == null)
         {
            param3 = new Margin(0);
         }
         if(param4 == null)
         {
            param4 = new Margin(0);
         }
         if(param5 == null)
         {
            param5 = new GridLayout();
         }
         this.ConfigList();
         this.SetGridLayout(param5);
         this.SetListItemView(param2,param3,param6);
         this.mScrollerViewMargin = param4;
         this.UpdateHorizontalAttributes();
         this.UpdateVerticalAttributes();
         this.SetDataFeed(param1);
      }
      
      public function Reset() : void
      {
         if(this.mGridLayout != null)
         {
            this.mGridLayout.RemoveGridView();
         }
      }
      
      public function SetGridLayout(param1:IGridLayout) : void
      {
         this.mGridLayout = param1;
         this.mGridLayout.SetGridView(this.mGridView);
      }
      
      public function SetListItemView(param1:Class, param2:Margin = null, param3:Boolean = false) : void
      {
         this.mGridLayout.SetCellView(param1,param2,param3);
         var _loc4_:Number = this.mGridLayout.GetCellBounds().height;
         this.mScrollerAmount = Math.max(this.mScrollerAmount,_loc4_ * 0.75);
      }
      
      public function SetListItemListener(param1:String, param2:Function) : void
      {
         this.mGridLayout.RegisterCellEventListener(param1);
         this.mGridView.addEventListener(GridEvent.CELL_EVENT.concat(param1),param2);
      }
      
      public function UnsetListItemListener(param1:String, param2:Function) : void
      {
         this.mGridLayout.UnregisterCellEventListener(param1);
         this.mGridView.removeEventListener(GridEvent.CELL_EVENT.concat(param1),param2);
      }
      
      public function SetCellViewAudioElementName(param1:String) : void
      {
         this.mGridLayout.SetCellViewAudioElementName(param1);
      }
      
      public function SetDataFeed(param1:IDataFeed) : void
      {
         this.mGridLayout.SetDataFeed(param1);
         param1.addEventListener(DataFeedEvent.REMOVE_ALL,this.OnDataFeedRemoveAll,false,0,true);
         param1.addEventListener(DataFeedEvent.SORT_FILTER,this.OnDataFeedSortFilter,false,0,true);
      }
      
      public function RemoveDataFeed() : void
      {
         var _loc1_:IDataFeed = null;
         if(this.mGridLayout)
         {
            _loc1_ = this.mGridLayout.GetDataFeed();
            if(_loc1_ != null)
            {
               _loc1_.removeEventListener(DataFeedEvent.REMOVE_ALL,this.OnDataFeedRemoveAll,false);
               _loc1_.removeEventListener(DataFeedEvent.SORT_FILTER,this.OnDataFeedSortFilter,false);
            }
            this.mGridLayout.RemoveDataFeed();
         }
      }
      
      public function ComputeLayoutBounds() : Rectangle
      {
         var _loc1_:Rectangle = this.GetContentLayoutBoundsRect();
         _loc1_.offset(-this.mScrollerViewMargin.mLeft,-this.mScrollerViewMargin.mTop);
         _loc1_.inflate(this.mScrollerViewMargin.Horizontal,this.mScrollerViewMargin.Vertical);
         return _loc1_;
      }
      
      public function GetGridView() : GridView
      {
         return this.mGridView;
      }
      
      override public function get width() : Number
      {
         return this.mcBackground.width;
      }
      
      override public function set width(param1:Number) : void
      {
         this.mcBackground.width = param1;
         this.UpdateHorizontalAttributes();
      }
      
      override public function get height() : Number
      {
         return this.mcBackground.height;
      }
      
      override public function set height(param1:Number) : void
      {
         this.mcBackground.height = param1;
         this.UpdateVerticalAttributes();
         this.RecalculateRangeOnResize();
      }
      
      public function get Controller() : SliderScrollerController
      {
         return this.mSliderScrollerController;
      }
      
      public function get ScrollerViewMargin() : Margin
      {
         return this.mScrollerViewMargin;
      }
      
      public function set ScrollerAmount(param1:Number) : void
      {
         this.mScrollerAmount = param1;
      }
      
      override protected function ConfigUI() : void
      {
         super.ConfigUI();
         this.ConfigList();
      }
      
      protected function ConfigList() : void
      {
         if(this.mGridView)
         {
            return;
         }
         this.mScrollerView.ApplyMask(true);
         this.mSliderScrollerController = new SliderScrollerController(this.mSlider);
         this.mScrollerView.SetController(this.mSliderScrollerController);
         var _loc1_:MouseWheelExtension = AddExtension(MouseWheelExtension) as MouseWheelExtension;
         _loc1_.SetCaptureZone(this);
         _loc1_.SetCallback(this.OnMouseWheelCapture);
         var _loc2_:IScrollListView = this.mScrollerView.mScrollableContent as IScrollListView;
         if(_loc2_)
         {
            this.mGridView = _loc2_.GetGridViewObject();
         }
         this.mGridView.addEventListener(GridEvent.RESIZE,this.OnGridViewResize,false,0,true);
         if(scaleX != 1 || scaleY != 1)
         {
            this.width *= scaleX;
            this.height *= scaleY;
            scaleX = 1;
            scaleY = 1;
         }
         this.mScrollerView.Initialize();
      }
      
      protected function OnGridViewResize(param1:GridEvent = null) : void
      {
         this.RecalculateRangeOnResize(param1);
      }
      
      protected function OnDataFeedRemoveAll(param1:DataFeedEvent) : void
      {
         this.mSlider.SetCurrentValue(0,false);
      }
      
      protected function OnDataFeedSortFilter(param1:DataFeedEvent) : void
      {
         if(param1.mbResetPosition)
         {
            this.mSlider.SetCurrentValue(0,false);
         }
      }
      
      protected function OnMouseWheelCapture(param1:MouseEvent) : void
      {
         var _loc2_:Number = param1.delta < 0 ? this.mScrollerAmount : -this.mScrollerAmount;
         this.mSlider.SetCurrentValue(_loc2_,false,false);
      }
      
      protected function GetContentLayoutBoundsRect() : Rectangle
      {
         var _loc1_:Rectangle = this.mGridLayout.GetLayoutBounds();
         var _loc2_:IScrollListView = this.mScrollerView.mScrollableContent as IScrollListView;
         if(_loc2_)
         {
            _loc1_ = _loc2_.ModifyLayoutBounds(_loc1_);
         }
         return _loc1_;
      }
      
      public function GetContentLayoutBoundsHeight() : int
      {
         return this.mGridLayout.GetLayoutBounds().height;
      }
      
      protected function RecalculateRangeOnResize(param1:GridEvent = null) : void
      {
         var _loc6_:Number = NaN;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:Rectangle = null;
         var _loc10_:Number = NaN;
         if(this.mGridLayout == null)
         {
            return;
         }
         var _loc2_:Rectangle = this.GetContentLayoutBoundsRect();
         var _loc3_:Rectangle = this.mScrollerView.GetScrollingRegion();
         var _loc4_:Number = 0;
         var _loc5_:Number = Math.max(0,Math.round(_loc2_.height - _loc3_.height));
         this.mSlider.SetThumbSize(_loc2_.height == 0 ? 1 : _loc3_.height / _loc2_.height);
         this.mSlider.SetValueRange(_loc4_,_loc5_);
         if(!param1 || this.mSlider.Value == 0 || !param1.mRectArray)
         {
            this.mSlider.SetCurrentValue(this.mSlider.Value,false,true);
         }
         else
         {
            _loc6_ = 0;
            _loc7_ = int(param1.mRectArray.length);
            _loc8_ = 0;
            while(_loc8_ < _loc7_)
            {
               _loc9_ = param1.mRectArray[_loc8_];
               _loc10_ = -this.mGridView.y;
               if(_loc9_.top < _loc10_)
               {
                  _loc6_ += _loc9_.height;
               }
               _loc8_++;
            }
            this.mSlider.SetCurrentValue(this.mSlider.Value + _loc6_,false,true);
         }
      }
      
      protected function UpdateHorizontalAttributes() : void
      {
         var _loc1_:Margin = this.mScrollerViewMargin;
         var _loc2_:Number = this.width;
         this.mScrollerView.x = _loc1_.mLeft;
         this.mScrollerView.width = _loc2_ - _loc1_.Horizontal;
         this.mGridView.width = _loc2_ - _loc1_.Horizontal;
         this.mSlider.x = _loc2_ - _loc1_.mRight + _loc1_.mRight * 0.5 - this.mSlider.width * 0.5;
      }
      
      protected function UpdateVerticalAttributes() : void
      {
         var _loc1_:Margin = this.mScrollerViewMargin;
         var _loc2_:Number = this.height;
         this.mScrollerView.y = _loc1_.mTop;
         this.mSlider.y = _loc1_.mTop;
         this.mScrollerView.height = this.mSlider.height = _loc2_ - _loc1_.Vertical;
         this.mGridView.height = _loc2_ - _loc1_.Vertical;
      }
      
      override public function AnimateIn(param1:int, param2:TweenParams, param3:Point = null) : int
      {
         var _loc8_:IAnimation = null;
         var _loc4_:int = param2.delay;
         var _loc5_:Vector.<IView> = this.mGridLayout.GetVisibleCells(this.mScrollerView.mcMask.getBounds(this),this);
         var _loc6_:int = Math.min(_loc5_.length,this.mGridLayout.GetDataFeed().length);
         var _loc7_:int = 0;
         while(_loc7_ < _loc6_)
         {
            _loc8_ = _loc5_[_loc7_] as IAnimation;
            if(_loc8_)
            {
               _loc8_.AnimateIn(param1 + _loc4_ * _loc7_,param2,param3);
            }
            _loc7_++;
         }
         return _loc4_ * _loc7_;
      }
   }
}

