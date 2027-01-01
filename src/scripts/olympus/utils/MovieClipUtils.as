package olympus.utils
{
   import flash.display.FrameLabel;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import olympus.io.CommunicationManager;
   
   public class MovieClipUtils
   {
      
      public static const INVALID_FRAME_NUM:int = -1;
      
      public function MovieClipUtils()
      {
         super();
      }
      
      public static function GetFrameNumberByLabel(param1:MovieClip, param2:String) : int
      {
         var _loc3_:FrameLabel = null;
         for each(_loc3_ in param1.currentLabels)
         {
            if(_loc3_.name == param2)
            {
               return _loc3_.frame;
            }
         }
         return INVALID_FRAME_NUM;
      }
      
      public static function AddFrameScript(param1:MovieClip, param2:String, param3:Function) : void
      {
         var _loc4_:int = GetFrameNumberByLabel(param1,param2);
         if(_loc4_ != INVALID_FRAME_NUM)
         {
            param1.addFrameScript(_loc4_ - 1,param3);
         }
      }
      
      public static function RemoveFrameScript(param1:MovieClip, param2:String) : void
      {
         var _loc3_:int = GetFrameNumberByLabel(param1,param2);
         if(_loc3_ != INVALID_FRAME_NUM)
         {
            param1.addFrameScript(_loc3_ - 1,null);
         }
      }
      
      public static function ScaleAndCenter(param1:MovieClip, param2:Number, param3:Number) : void
      {
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc4_:Number = param1.width;
         var _loc5_:Number = param1.height;
         var _loc10_:Number = 0;
         _loc6_ = param2 / _loc4_;
         _loc7_ = param3 / _loc5_;
         _loc8_ = Math.min(_loc6_,_loc7_);
         param1.width = _loc9_ = _loc4_ * _loc8_;
         param1.height = _loc10_ = _loc5_ * _loc8_;
         param1.x = 0.5 * (param2 - _loc9_);
         param1.y = 0.5 * (param3 - _loc10_);
      }
      
      public static function DisableMouseScrollOnClip(param1:MovieClip) : void
      {
         param1.addEventListener(MouseEvent.ROLL_OVER,SetScrollEnabled,false,0,true);
         param1.addEventListener(MouseEvent.ROLL_OUT,SetScrollEnabled,false,0,true);
         param1.addEventListener(Event.REMOVED_FROM_STAGE,SetScrollEnabled,false,0,true);
      }
      
      protected static function SetScrollEnabled(param1:Event) : void
      {
         CommunicationManager.CallGameService("SetScrollEnabled",param1.type == MouseEvent.ROLL_OUT || param1.type == Event.REMOVED_FROM_STAGE,true);
      }
      
      public static function EmptyHitArea(param1:Sprite) : void
      {
         var _loc2_:Sprite = null;
         if(param1.hitArea == null)
         {
            _loc2_ = new Sprite();
            param1.addChild(_loc2_);
            param1.hitArea = _loc2_;
         }
      }
   }
}

