package gamedata.shared
{
   public final class SimAgeTypes
   {
      
      public static const BABY:int = 1 << 0;
      
      public static const TODDLER:int = 1 << 1;
      
      public static const CHILD:int = 1 << 2;
      
      public static const TEEN:int = 1 << 3;
      
      public static const YOUNGADULT:int = 1 << 4;
      
      public static const ADULT:int = 1 << 5;
      
      public static const ELDER:int = 1 << 6;
      
      public static const INFANT:int = 1 << 7;
      
      public static const MAX:int = 1 << 8;
      
      public function SimAgeTypes()
      {
         super();
      }
      
      public static function IsBaby(param1:int) : Boolean
      {
         return param1 == BABY;
      }
      
      public static function IsInfant(param1:int) : Boolean
      {
         return param1 == INFANT;
      }
      
      public static function IsToddler(param1:int) : Boolean
      {
         return param1 == TODDLER;
      }
      
      public static function IsToddlerOrYounger(param1:int) : Boolean
      {
         return param1 == BABY || param1 == INFANT || param1 == TODDLER;
      }
      
      public static function IsChild(param1:int) : Boolean
      {
         return param1 == CHILD;
      }
      
      public static function IsChildOrYounger(param1:int) : Boolean
      {
         return param1 == BABY || param1 == INFANT || param1 == TODDLER || param1 == CHILD;
      }
      
      public static function IsTeenOrOlder(param1:int) : Boolean
      {
         return param1 == TEEN || param1 == YOUNGADULT || param1 == ADULT || param1 == ELDER;
      }
      
      public static function IsTeen(param1:int) : Boolean
      {
         return param1 == TEEN;
      }
      
      public static function IsYoungAdult(param1:int) : Boolean
      {
         return param1 == YOUNGADULT;
      }
      
      public static function IsYoungAdultOrOlder(param1:int) : Boolean
      {
         return param1 == YOUNGADULT || param1 == ADULT || param1 == ELDER;
      }
      
      public static function IsAdultOrOlder(param1:int) : Boolean
      {
         return param1 == ADULT || param1 == ELDER;
      }
      
      public static function IsElder(param1:int) : Boolean
      {
         return param1 == ELDER;
      }
      
      public static function IsPuppyOrKitten(param1:int) : Boolean
      {
         return param1 == CHILD;
      }
      
      public static function IsValidAge(param1:int) : Boolean
      {
         return IsTeenOrOlder(param1) || IsChildOrYounger(param1);
      }
      
      public static function CompareAges(param1:int, param2:int) : int
      {
         var _loc3_:int = -1;
         switch(param1)
         {
            case BABY:
               _loc3_ = param2 == BABY ? 0 : (param2 == INFANT || param2 == TODDLER || param2 == CHILD || param2 == TEEN || param2 == YOUNGADULT || param2 == ADULT || param2 == ELDER || param2 == MAX ? -1 : 1);
               break;
            case INFANT:
               _loc3_ = param2 == INFANT ? 0 : (param2 == TODDLER || param2 == CHILD || param2 == TEEN || param2 == YOUNGADULT || param2 == ADULT || param2 == ELDER || param2 == MAX ? -1 : 1);
               break;
            case TODDLER:
               _loc3_ = param2 == TODDLER ? 0 : (param2 == CHILD || param2 == TEEN || param2 == YOUNGADULT || param2 == ADULT || param2 == ELDER || param2 == MAX ? -1 : 1);
               break;
            case CHILD:
               _loc3_ = param2 == CHILD ? 0 : (param2 == TEEN || param2 == YOUNGADULT || param2 == ADULT || param2 == ELDER || param2 == MAX ? -1 : 1);
               break;
            case TEEN:
               _loc3_ = param2 == TEEN ? 0 : (param2 == YOUNGADULT || param2 == ADULT || param2 == ELDER || param2 == MAX ? -1 : 1);
               break;
            case YOUNGADULT:
               _loc3_ = param2 == YOUNGADULT ? 0 : (param2 == ADULT || param2 == ELDER || param2 == MAX ? -1 : 1);
               break;
            case ADULT:
               _loc3_ = param2 == ADULT ? 0 : (param2 == ELDER || param2 == MAX ? -1 : 1);
               break;
            case ELDER:
               _loc3_ = param2 == ELDER ? 0 : (param2 == MAX ? -1 : 1);
               break;
            case MAX:
               _loc3_ = param2 == MAX ? 0 : 1;
         }
         return _loc3_;
      }
   }
}

