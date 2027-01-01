package olympus.utils
{
   public class DateUtils
   {
      
      public function DateUtils()
      {
         super();
      }
      
      public static function DateDST() : Date
      {
         var _loc1_:Date = new Date();
         _loc1_.setUTCFullYear(1970,0,1);
         _loc1_.setUTCHours(0,0,0,0);
         return _loc1_;
      }
      
      public static function DateToLocalizationDayOfWeekToken(param1:Date) : Object
      {
         return DayToLocalizationDayOfWeekToken(param1.getDay());
      }
      
      public static function DayToLocalizationDayOfWeekToken(param1:int) : Object
      {
         var _loc2_:Object = new Object();
         _loc2_["date"] = (param1 + 6) % 7 + 1;
         return _loc2_;
      }
      
      public static function DateToLocalizationToken(param1:Date) : Object
      {
         var _loc2_:Object = new Object();
         _loc2_["fullYear"] = param1.fullYear;
         _loc2_["month"] = param1.month + 1;
         _loc2_["date"] = param1.date;
         _loc2_["hours"] = param1.hours;
         _loc2_["minutes"] = param1.minutes;
         return _loc2_;
      }
      
      public static function DateTimeObjectToDate(param1:Object, param2:Date) : void
      {
         if(param1["utc"])
         {
            param2.setUTCFullYear(param1.fullYear,param1.month,param1.date);
            param2.setUTCHours(param1.hours,param1.minutes,param1.seconds,param1.milliseconds);
         }
         else
         {
            param2.setFullYear(param1.fullYear,param1.month,param1.date);
            param2.setHours(param1.hours,param1.minutes,param1.seconds,param1.milliseconds);
         }
      }
   }
}

