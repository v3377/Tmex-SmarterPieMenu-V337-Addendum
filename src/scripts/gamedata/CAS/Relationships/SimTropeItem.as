package gamedata.CAS.Relationships
{
   import olympus.core.OlympusObject;
   import olympus.localization.LocKey;
   
   public class SimTropeItem extends OlympusObject
   {
      
      public var directionality:uint;
      
      public var display_name:LocKey = new LocKey();
      
      public var trope_id:String;
      
      public function SimTropeItem(param1:Object = null)
      {
         super(param1);
      }
   }
}

