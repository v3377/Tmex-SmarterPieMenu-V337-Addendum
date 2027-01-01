package gamedata.Gameplay.shared
{
   import gamedata.shared.SimAgeTypes;
   import olympus.core.OlympusObject;
   import olympus.io.CommunicationManager;
   import olympus.localization.KeysGP;
   import olympus.localization.LocKey;
   
   public class AgeUpdate extends OlympusObject
   {
      
      public static const MIN_AGE:uint = 0;
      
      public static const MAX_AGE:uint = 100;
      
      public static const ageGroups:Object = {
         (SimAgeTypes.BABY.toString()):KeysGP.SIM_INFO_AGE_BABY,
         (SimAgeTypes.INFANT.toString()):KeysGP.SIM_INFO_AGE_INFANT,
         (SimAgeTypes.TODDLER.toString()):KeysGP.SIM_INFO_AGE_TODDLER,
         (SimAgeTypes.CHILD.toString()):KeysGP.SIM_INFO_AGE_CHILD,
         (SimAgeTypes.TEEN.toString()):KeysGP.SIM_INFO_AGE_TEEN,
         (SimAgeTypes.YOUNGADULT.toString()):KeysGP.SIM_INFO_AGE_YOUNGADULT,
         (SimAgeTypes.ADULT.toString()):KeysGP.SIM_INFO_AGE_ADULT,
         (SimAgeTypes.ELDER.toString()):KeysGP.SIM_INFO_AGE_ELDER
      };
      
      public static const ageIconLabels:Object = {
         (SimAgeTypes.BABY.toString()):"BabyIcon",
         (SimAgeTypes.INFANT.toString()):"InfantIcon",
         (SimAgeTypes.TODDLER.toString()):"ToddlerIcon",
         (SimAgeTypes.CHILD.toString()):"ChildIcon",
         (SimAgeTypes.TEEN.toString()):"TeenIcon",
         (SimAgeTypes.YOUNGADULT.toString()):"YoungAdultIcon",
         (SimAgeTypes.ADULT.toString()):"AdultIcon",
         (SimAgeTypes.ELDER.toString()):"ElderIcon",
         (SimAgeTypes.MAX.toString()):"DeathIcon"
      };
      
      public var simId:String;
      
      public var age:uint;
      
      public var ageString:LocKey;
      
      public var nextAge:uint;
      
      public var nextAgeString:LocKey = new LocKey();
      
      public function AgeUpdate(param1:Object = null)
      {
         super(param1);
      }
      
      public static function ConvertAgeToString(param1:uint) : LocKey
      {
         return ageGroups[param1.toString()];
      }
      
      public static function GetNextAge(param1:uint) : uint
      {
         var _loc2_:uint = 0;
         return CommunicationManager.CallGameService("GetSimNextAge",param1,false) as uint;
      }
      
      public static function GetIconName(param1:uint) : String
      {
         return ageIconLabels[param1.toString()];
      }
      
      override public function ParseObject(param1:Object) : void
      {
         super.ParseObject(param1);
         this.ageString = AgeUpdate.ConvertAgeToString(this.age);
         this.nextAge = AgeUpdate.GetNextAge(this.age);
         this.nextAgeString = AgeUpdate.ConvertAgeToString(this.nextAge);
      }
   }
}

