package widgets.Gameplay.PieMenu.constants
{
   import olympus.core.widget.Margin;
   import olympus.motion.Easing;
   import olympus.motion.TweenParams;
   
   public final class PieMenuTunables
   {
      
      public static const FRAME_LABEL_PREFIXES:String = "option";
      
      public static const EMPTY_FRAME_LABEL:String = "option0";
      
      public static const GO_HERE_ONE_OPTION:String = "goHereOneOption";
      
      public static const FRAME_LABEL_APPEAR_IN_END_POSTFIX:String = "_appear_end";
      
      public static const FRAME_LABEL_ANIMATE_OUT_POSTFIX:String = "_animateout";
      
      public static const FRAME_LABEL_ANIMATE_OUT_END_POSTFIX:String = "_animateout_end";
      
      public static const FRAME_LABEL_OFFSET_POSTFIX:String = "_offset";
      
      public static const MAX_NUM_OPTIONS:int = 9;
      
      public static const OPTION_TEXT_PADDING:Number = 25;
      
      public static const OPTION_ICON_PADDING:Number = 4;
      
      public static const OPTION_ICON_SIZE:Number = 24;
      
      public static const OPTION_MAX_LENGTH:Number = 320;
      
      public static const OPTION_MOODCAP_PADDING:Number = 5;
      
      public static const OPTION_DROP_SHADOW:Number = 13;
      
      public static const CATEGORY_ICON_SIZE:Number = 46;
      
      public static const OPTION_HIT_AREA_BUFFER_WIDTH:Array = [45,45,45,35,35,35,35,25];
      
      public static const MAX_LENGTH_BEFORE_OFFSET:Array = [0,0,0,190,190,280,280,280,280];
      
      public static const CLOSE_MENU_RADIUS:Number = 50;
      
      public static const OPTION_ROLL_OVER_SCALE:Number = 1.1;
      
      public static const OPTION_MOUSE_OVER_TWEEN_PARAMS:TweenParams = TweenParams.TweenParam().Delay(0).Duration(200).Ease(Easing.easeOutBack).StartProps({
         "scaleX":1,
         "scaleY":1
      }).EndProps({
         "scaleX":OPTION_ROLL_OVER_SCALE,
         "scaleY":OPTION_ROLL_OVER_SCALE
      });
      
      public static const OPTION_MOUSE_OUT_TWEEN_PARAMS:TweenParams = TweenParams.TweenParam().Delay(0).Duration(200).Ease(Easing.easeOutBack).StartProps({
         "scaleX":OPTION_ROLL_OVER_SCALE,
         "scaleY":OPTION_ROLL_OVER_SCALE
      }).EndProps({
         "scaleX":1,
         "scaleY":1
      });
      
      public static const TRAVEL_BUTTON_DISMISS_TIMER:uint = 5000;
      
      public static const SCREEN_MARGIN:Margin = new Margin(30,50,30,50);
      
      public function PieMenuTunables()
      {
         super();
      }
   }
}

