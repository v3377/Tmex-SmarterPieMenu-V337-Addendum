package gamedata.shared
{
   import olympus.core.OlympusObject;
   import olympus.localization.LocKey;
   
   public class PackFilterData extends OlympusObject
   {
      
      public var packId:int;
      
      public var title:LocKey = new LocKey();
      
      public var icon:String;
      
      public var packType:int;
      
      public var packSubType:int;
      
      public function PackFilterData(param1:Object = null)
      {
         super(param1);
      }
   }
}

