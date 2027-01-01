package gamedata.Gameplay.shared
{
   import gamedata.shared.ResourceKey;
   import olympus.core.OlympusObject;
   import olympus.io.CommunicationManager;
   import olympus.localization.LocKey;
   
   public class LotInfoItem extends OlympusObject
   {
      
      public var zone_id:String;
      
      public var name:String;
      
      public var world_id:uint;
      
      public var lot_template_id:uint;
      
      public var lot_description_id:String;
      
      public var household_name:String;
      
      public var venue_type_name:LocKey = new LocKey();
      
      public var venue_type:ResourceKey = new ResourceKey();
      
      public var houseDescriptionId:String;
      
      public var regionDescription:String;
      
      public function LotInfoItem(param1:Object = null)
      {
         super(param1);
      }
      
      override public function ParseObject(param1:Object) : void
      {
         super.ParseObject(param1);
         if(!this.venue_type_name.IsValid())
         {
            this.venue_type_name = null;
         }
         var _loc2_:Object = CommunicationManager.CallGameService("GetHouseDescriptionFromLotAndTemplateId",{
            "lotDescriptionId":this.lot_description_id,
            "lotTemplateId":this.lot_template_id
         });
         if(_loc2_)
         {
            this.houseDescriptionId = _loc2_.id;
         }
      }
   }
}

