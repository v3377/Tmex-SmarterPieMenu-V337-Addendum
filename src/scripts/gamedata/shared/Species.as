package gamedata.shared
{
   public final class Species
   {
      
      public static const TYPE_NONE:uint = 0;
      
      public static const TYPE_HUMAN:uint = 1;
      
      public static const TYPE_DOG:uint = 2;
      
      public static const TYPE_CAT:uint = 3;
      
      public static const TYPE_SMALLDOG:uint = 4;
      
      public static const TYPE_FOX:uint = 5;
      
      public static const ICON_PET_MOLECULE_BG:String = "0x936437a8a5b43306";
      
      public function Species()
      {
         super();
      }
      
      public static function IsPet(param1:uint) : Boolean
      {
         if(param1 == TYPE_DOG || param1 == TYPE_CAT || param1 == TYPE_SMALLDOG)
         {
            return true;
         }
         return false;
      }
      
      public static function IsDog(param1:uint) : Boolean
      {
         return param1 == TYPE_DOG || param1 == TYPE_SMALLDOG;
      }
      
      public static function IsCat(param1:uint) : Boolean
      {
         return param1 == TYPE_CAT;
      }
      
      public static function IsSmallPet(param1:uint) : Boolean
      {
         return param1 == TYPE_CAT || param1 == TYPE_SMALLDOG;
      }
      
      public static function IsFox(param1:uint) : Boolean
      {
         return param1 == TYPE_FOX;
      }
      
      public static function IsHuman(param1:uint) : Boolean
      {
         return param1 <= TYPE_HUMAN;
      }
      
      public static function ExtendedSpeciesToSpecies(param1:uint) : uint
      {
         switch(param1)
         {
            case TYPE_SMALLDOG:
               return TYPE_DOG;
            default:
               return param1;
         }
      }
      
      public static function GetSpeciesSortPriority(param1:uint) : int
      {
         switch(param1)
         {
            case TYPE_HUMAN:
               return 0;
            case TYPE_DOG:
               return 1;
            case TYPE_SMALLDOG:
               return 2;
            case TYPE_CAT:
               return 3;
            default:
               return 4;
         }
      }
   }
}

