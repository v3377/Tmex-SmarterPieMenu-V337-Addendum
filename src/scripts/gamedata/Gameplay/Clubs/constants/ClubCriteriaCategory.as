package gamedata.Gameplay.Clubs.constants
{
   import gamedata.GameContent;
   import olympus.controls.objects.MenuItem;
   import olympus.localization.KeysGP;
   import olympus.localization.LocKey;
   
   public class ClubCriteriaCategory
   {
      
      public static const SKILL:uint = 0;
      
      public static const TRAIT:uint = 1;
      
      public static const RELATIONSHIP:uint = 2;
      
      public static const CAREER:uint = 3;
      
      public static const HOUSEHOLD_VALUE:uint = 4;
      
      public static const AGE:uint = 5;
      
      public static const CLUB_MEMBERSHIP:uint = 6;
      
      public static const FAME_RANK:uint = 7;
      
      public static const EVERYONE:uint = uint.MAX_VALUE - 1;
      
      public static const ICON_DEFAULT:String = "0x91258c3a36f1dda7";
      
      public static const ICON_RULES_DEFAULT:String = "0xffbeeca058178d7e";
      
      protected static const ICON_SKILL:String = "0x7f04e7fccff0e2f7";
      
      protected static const ICON_TRAIT:String = "0xd7d62a08641d1eb4";
      
      protected static const ICON_RELATIONSHIP:String = "0x8661e30727264cb2";
      
      protected static const ICON_CAREER:String = "0x798fa2c519896ec6";
      
      protected static const ICON_HOUSEHOLD_VALUE:String = "0x18ce0d66c8df2891";
      
      protected static const ICON_AGE:String = "0x209877f65215b6a1";
      
      protected static const ICON_CLUB_MEMBERSHIP:String = "0x3eb1bee99229d3cf";
      
      protected static const ICON_FAME_RANK:String = "0xa875d56ec15a93ae";
      
      protected static const ICON_EVERYONE:String = "0x0aa8db0027bffba3";
      
      public static const ADMISSION_CATEGORIES:Array = [new MenuItem(KeysGP.CLUB_CRITERIA_CATEGORY_AGE.toString(),AGE,true,ICON_AGE),new MenuItem(KeysGP.CLUB_CRITERIA_CATEGORY_CAREER.toString(),CAREER,true,ICON_CAREER),new MenuItem(KeysGP.CLUB_CRITERIA_CATEGORY_RELATIONSHIP.toString(),RELATIONSHIP,true,ICON_RELATIONSHIP),new MenuItem(KeysGP.CLUB_CRITERIA_CATEGORY_HOUSEHOLD_VALUE.toString(),HOUSEHOLD_VALUE,true,ICON_HOUSEHOLD_VALUE),new MenuItem(KeysGP.CLUB_CRITERIA_CATEGORY_TRAIT.toString(),TRAIT,true,ICON_TRAIT),new MenuItem(KeysGP.CLUB_CRITERIA_CATEGORY_SKILL.toString(),SKILL,true,ICON_SKILL)];
      
      public static const ADMISSION_CATEGORY_FAME:MenuItem = new MenuItem(KeysGP.CLUB_CRITERIA_CATEGORY_FAME_RANK.toString(),FAME_RANK,true,ICON_FAME_RANK);
      
      public static const CONDUCT_RULE_CATEGORIES:Array = [new MenuItem(KeysGP.CLUB_CRITERIA_CATEGORY_EVERYONE.toString(),EVERYONE,true,ICON_EVERYONE),new MenuItem(KeysGP.CLUB_CRITERIA_CATEGORY_CLUB.toString(),CLUB_MEMBERSHIP,true,ICON_CLUB_MEMBERSHIP),new MenuItem(KeysGP.CLUB_CRITERIA_CATEGORY_AGE.toString(),AGE,true,ICON_AGE)];
      
      public static const CATEGORY_DO_THIS:Boolean = true;
      
      public static const CATEGORY_DONT_DO_THIS:Boolean = false;
      
      public static const ICON_DO_THIS:String = "0x7d6ce658c6cde7a9";
      
      public static const ICON_DONT_DO_THIS:String = "0xde4080c27f5e8b6b";
      
      public static const DOS_DONTS_CATEGORIES:Array = [new MenuItem(KeysGP.CLUB_CRITERIA_CONDUCT_DO_THIS.toString(),CATEGORY_DO_THIS,true,ICON_DO_THIS),new MenuItem(KeysGP.CLUB_CRITERIA_CONDUCT_DONT_DO_THIS.toString(),CATEGORY_DONT_DO_THIS,true,ICON_DONT_DO_THIS)];
      
      public function ClubCriteriaCategory()
      {
         super();
      }
      
      public static function GetAdmissionCategories() : Array
      {
         if(GameContent.HAS_EP06)
         {
            return ADMISSION_CATEGORIES.concat(ADMISSION_CATEGORY_FAME);
         }
         return ADMISSION_CATEGORIES;
      }
      
      public static function GetCategoryIcon(param1:uint) : String
      {
         switch(param1)
         {
            case SKILL:
               return ICON_SKILL;
            case TRAIT:
               return ICON_TRAIT;
            case RELATIONSHIP:
               return ICON_RELATIONSHIP;
            case CAREER:
               return ICON_CAREER;
            case HOUSEHOLD_VALUE:
               return ICON_HOUSEHOLD_VALUE;
            case AGE:
               return ICON_AGE;
            case CLUB_MEMBERSHIP:
               return ICON_CLUB_MEMBERSHIP;
            case FAME_RANK:
               return ICON_FAME_RANK;
            case EVERYONE:
               return ICON_EVERYONE;
            default:
               return ICON_DEFAULT;
         }
      }
      
      public static function GetCategoryTooltipLocKey(param1:int, param2:Boolean = false, param3:Boolean = true) : LocKey
      {
         switch(param1)
         {
            case SKILL:
               return KeysGP.CLUB_RULES_TOOLTIP_CATEGORY_SKILL;
            case TRAIT:
               return KeysGP.CLUB_RULES_TOOLTIP_CATEGORY_TRAIT;
            case RELATIONSHIP:
               return KeysGP.CLUB_RULES_TOOLTIP_CATEGORY_REL;
            case CAREER:
               return KeysGP.CLUB_RULES_TOOLTIP_CATEGORY_CAREER;
            case HOUSEHOLD_VALUE:
               return KeysGP.CLUB_RULES_TOOLTIP_CATEGORY_HH_VALUE;
            case AGE:
               return param2 ? KeysGP.CLUB_RULES_TOOLTIP_CATEGORY_AGE_TARGETED : KeysGP.CLUB_RULES_TOOLTIP_CATEGORY_AGE;
            case CLUB_MEMBERSHIP:
               return KeysGP.CLUB_RULES_TOOLTIP_CATEGORY_CLUB_TARGETED;
            case FAME_RANK:
               return KeysGP.CLUB_RULES_TOOLTIP_CATEGORY_FAME_RANK;
            case EVERYONE:
               return param3 ? KeysGP.CLUB_RULES_TOOLTIP_CATEGORY_EVERYONE : KeysGP.CLUB_RULES_TOOLTIP_CATEGORY_ANYONE;
            default:
               return null;
         }
      }
   }
}

