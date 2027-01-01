package gamedata.Gameplay.Pickers
{
   import gamedata.Gameplay.Clubs.ClubBuildingInfo;
   import gamedata.Gameplay.shared.AgeUpdate;
   import olympus.core.OlympusObject;
   import olympus.io.CommunicationManager;
   import olympus.objects.RelationshipInfo;
   
   public class SimPickerRowData extends OlympusObject
   {
      
      public var base_data:PickerBaseRowData = new PickerBaseRowData();
      
      public var sim_id:String;
      
      public var select_default:Boolean;
      
      public var failed_criteria:Array = [uint];
      
      public var account_id:String;
      
      public var career_track_id:String;
      
      public var relTracks:Array;
      
      public var nonTrackedBitIcons:Array;
      
      public var ownerId:String;
      
      public var roleData:Object;
      
      public var situationData:Object;
      
      public var simLocation:String;
      
      protected var mAge:uint;
      
      protected var mSimName:String;
      
      protected var mClubBuildingInfo:ClubBuildingInfo;
      
      protected var mRelInfo:RelationshipInfo;
      
      public function SimPickerRowData(param1:Object = null)
      {
         super(param1);
         var _loc2_:AgeUpdate = new AgeUpdate(CommunicationManager.CallGameService("GetSimAge",this.sim_id));
         this.mAge = _loc2_.age;
         FixupArray(this.failed_criteria);
      }
      
      public function get SimName() : String
      {
         return this.mSimName;
      }
      
      public function set SimName(param1:String) : void
      {
         this.mSimName = param1;
      }
      
      public function get Age() : uint
      {
         return this.mAge;
      }
      
      public function get ClubInfo() : ClubBuildingInfo
      {
         return this.mClubBuildingInfo;
      }
      
      public function set ClubInfo(param1:ClubBuildingInfo) : *
      {
         this.mClubBuildingInfo = param1;
      }
      
      public function get RelInfo() : RelationshipInfo
      {
         return this.mRelInfo;
      }
      
      public function set RelInfo(param1:RelationshipInfo) : *
      {
         this.mRelInfo = param1;
      }
   }
}

