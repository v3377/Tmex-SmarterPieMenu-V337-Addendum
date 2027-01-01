package gamedata.shared
{
   import olympus.localization.Keys;
   import olympus.localization.LocKey;
   
   public final class SimGenderTypes
   {
      
      public static const MALE:int = 4096 << 0;
      
      public static const FEMALE:int = 4096 << 1;
      
      public static const UNIVERSAL:int = MALE | FEMALE;
      
      public static const ALL_GENDERS:Array = [MALE,FEMALE];
      
      protected static const FRAME_LABEL_FEMALE:String = "female";
      
      protected static const FRAME_LABEL_MALE:String = "male";
      
      public static const MALE_IMAGE:String = "0xae93c6bea12333ea";
      
      public static const FEMALE_IMAGE:String = "0xadc9c02cf9ac156b";
      
      public function SimGenderTypes()
      {
         super();
      }
      
      public static function IsFemale(param1:int) : Boolean
      {
         return param1 == FEMALE;
      }
      
      public static function IsMale(param1:int) : Boolean
      {
         return param1 == MALE;
      }
      
      public static function IsValidGender(param1:int) : Boolean
      {
         return param1 == FEMALE || param1 == MALE;
      }
      
      public static function GetIconFrameLabel(param1:int) : String
      {
         return IsFemale(param1) ? FRAME_LABEL_FEMALE : FRAME_LABEL_MALE;
      }
      
      public static function GetImage(param1:int) : String
      {
         return IsFemale(param1) ? FEMALE_IMAGE : MALE_IMAGE;
      }
      
      public static function GetGenderStringKey(param1:int, param2:uint, param3:Boolean = false) : LocKey
      {
         if(param1 == FEMALE)
         {
            switch(Species.ExtendedSpeciesToSpecies(param2))
            {
               case Species.TYPE_DOG:
                  return Keys.GENERIC_DOG_FEMALE;
               case Species.TYPE_CAT:
                  return Keys.GENERIC_CAT_FEMALE;
               case Species.TYPE_FOX:
                  return Keys.GENERIC_FOX_FEMALE;
               default:
                  return param3 ? Keys.CUSTOM_FEMALE : Keys.GENERIC_SIM_FEMALE;
            }
         }
         else
         {
            if(param1 != MALE)
            {
               if(param1 == UNIVERSAL)
               {
                  return Keys.GENERIC_GENDER_UNIVERSAL;
               }
               return null;
            }
            switch(Species.ExtendedSpeciesToSpecies(param2))
            {
               case Species.TYPE_DOG:
                  return Keys.GENERIC_DOG_MALE;
               case Species.TYPE_CAT:
                  return Keys.GENERIC_CAT_MALE;
               case Species.TYPE_FOX:
                  return Keys.GENERIC_FOX_MALE;
               default:
                  return param3 ? Keys.CUSTOM_MALE : Keys.GENERIC_SIM_MALE;
            }
         }
      }
   }
}

