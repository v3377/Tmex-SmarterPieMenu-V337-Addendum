package gamedata.CAS.shared
{
   import gamedata.CAS.GenderOptions.GenderOptionsList;
   import gamedata.CAS.Relationships.CASSimTropesStaticData;
   import olympus.constants.GameStates;
   import olympus.io.CommunicationManager;
   
   public class CASStateData
   {
      
      public static var sIsFullEditingEnabled:Object;
      
      public static var sSimInfo:SimInfo;
      
      public static var sSimTropeData:CASSimTropesStaticData;
      
      protected static const CAS_STATE_DATA_STRING:String = "CASStateData";
      
      public static var sCASSubState:uint = 0;
      
      public function CASStateData()
      {
         super();
      }
      
      public static function AddListeners(param1:CommunicationManager) : void
      {
         param1.AddMessageListener("GameStateChanged",HandleGameStateChanged,CAS_STATE_DATA_STRING);
         param1.AddMessageListener("CASSetSubState",HandleCASSetSubState,CAS_STATE_DATA_STRING);
      }
      
      public static function get IsFullEditingEnabled() : Boolean
      {
         if(sIsFullEditingEnabled == null)
         {
            sIsFullEditingEnabled = CommunicationManager.CallGameService("CasIsFullEditingEnabled") as Boolean;
         }
         return Boolean(sIsFullEditingEnabled);
      }
      
      public static function GetCurrentSimInfo(param1:Boolean = false) : SimInfo
      {
         if(!sSimInfo || param1)
         {
            sSimInfo = new SimInfo(CommunicationManager.CallGameService("CASGetSimInfo"));
         }
         return sSimInfo;
      }
      
      public static function get SimTropeData() : CASSimTropesStaticData
      {
         if(!sSimTropeData)
         {
            sSimTropeData = new CASSimTropesStaticData(CommunicationManager.CallGameService("GetTropesTuning"));
         }
         return sSimTropeData;
      }
      
      public static function GetGenderOptionsData() : GenderOptionsList
      {
         return new GenderOptionsList(CommunicationManager.CallGameService("CasGetGenderOptionsData"));
      }
      
      protected static function HandleGameStateChanged(param1:uint) : void
      {
         sIsFullEditingEnabled = null;
         sSimInfo = null;
         sSimTropeData = null;
         CASConfiguration.ResetConfiguration();
         if(param1 == GameStates.CAS)
         {
            CASConfiguration.DetermineConfiguration();
            SimTropeData.SetupRelationshipTypeToTropesMap();
            sCASSubState = 0;
         }
      }
      
      protected static function HandleCASSetSubState(param1:uint) : void
      {
         SetCASSubState(param1);
      }
      
      public static function SetCASSubState(param1:uint) : void
      {
         var _loc2_:uint = 0;
         if(sCASSubState != param1)
         {
            _loc2_ = sCASSubState;
            sCASSubState = param1;
            CommunicationManager.SendUIMessage("CASSubStateChanged",{
               "prevState":_loc2_,
               "newState":param1
            });
         }
      }
      
      public static function GetCASSubState() : uint
      {
         return sCASSubState;
      }
   }
}

