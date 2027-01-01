package olympus.objects
{
   import gamedata.shared.ResourceKey;
   import olympus.core.OlympusObject;
   import olympus.io.CommunicationManager;
   import olympus.localization.LocKey;
   
   public class RelationshipBitInfo extends OlympusObject
   {
      
      public var bitId:String;
      
      public var iconId:ResourceKey = new ResourceKey();
      
      public var name:LocKey = new LocKey();
      
      public var description:LocKey = new LocKey();
      
      public var end_time:String;
      
      public var visible:Boolean;
      
      protected var bTimeoutEnabled:Boolean;
      
      public function RelationshipBitInfo(param1:Object = null)
      {
         super(param1);
         this.bTimeoutEnabled = this.end_time != null;
      }
      
      public function IsBitExpired() : Boolean
      {
         return this.bTimeoutEnabled && this.GetRemainingTicks() <= 0;
      }
      
      protected function GetRemainingTicks() : int
      {
         var _loc1_:int = 0;
         if(this.bTimeoutEnabled)
         {
            return int(CommunicationManager.CallGameService("ComputeRemainingTime",{"targetTime":this.end_time}));
         }
         return 0;
      }
   }
}

