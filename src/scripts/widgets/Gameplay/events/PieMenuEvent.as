package widgets.Gameplay.events
{
   import flash.events.Event;
   
   public class PieMenuEvent extends Event
   {
      
      public static const OPTION_SELECTED:String = "pieMenuOptionSelected";
      
      public static const CATEGORY_OPENED:String = "pieMenuCategoryOpened";
      
      public static const CATEGORY_CLOSED:String = "pieMenuCategoryClosed";
      
      public static const MENU_CANCELLED:String = "pieMenuCancelled";
      
      public static const MENU_MOVED:String = "pieMenuMoved";
      
      public static const MENU_REFOCUSED:String = "pieMenuRefocused";
      
      public var data:Object;
      
      public function PieMenuEvent(param1:String, param2:Boolean = false, param3:Boolean = false, param4:Object = null)
      {
         super(param1,param2,param3);
         this.data = param4;
      }
      
      public static function OptionSelected(param1:Object) : PieMenuEvent
      {
         var _loc2_:PieMenuEvent = new PieMenuEvent(OPTION_SELECTED);
         _loc2_.data = param1;
         return _loc2_;
      }
      
      public static function CategoryOpened(param1:Object) : PieMenuEvent
      {
         var _loc2_:PieMenuEvent = new PieMenuEvent(CATEGORY_OPENED);
         _loc2_.data = param1;
         return _loc2_;
      }
      
      public static function CategoryClosed(param1:Object) : PieMenuEvent
      {
         var _loc2_:PieMenuEvent = new PieMenuEvent(CATEGORY_CLOSED);
         _loc2_.data = param1;
         return _loc2_;
      }
      
      public static function MenuCancelled() : PieMenuEvent
      {
         return new PieMenuEvent(MENU_CANCELLED);
      }
      
      public static function MenuMoved() : PieMenuEvent
      {
         return new PieMenuEvent(MENU_MOVED);
      }
      
      public static function MenuRefocused() : PieMenuEvent
      {
         return new PieMenuEvent(MENU_REFOCUSED);
      }
      
      override public function clone() : Event
      {
         return new PieMenuEvent(type,bubbles,cancelable,this.data);
      }
      
      override public function toString() : String
      {
         return formatToString("PieMenuEvent","type","bubbles","cancelable","data");
      }
   }
}

