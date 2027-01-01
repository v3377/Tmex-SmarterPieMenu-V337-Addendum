package gamedata.BuildBuy.shared
{
   import gamedata.BuildBuy.Venues.VenueInfo;
   import gamedata.GameEntry.shared.HouseholdData;
   import gamedata.GameTray.SetMoney;
   import gamedata.Gameplay.Business.BusinessData;
   import gamedata.Gameplay.Careers.GigInfo;
   import olympus.core.Ticker;
   import olympus.events.TickerEvent;
   import olympus.io.CommunicationManager;
   import widgets.BuildBuy.data.PurchaseAvailabilityData;
   
   public class BuildBuyStateData
   {
      
      protected static var sbIsLotEditable:Object;
      
      protected static var sAvailabilityData:PurchaseAvailabilityData;
      
      protected static var sCommunicationManager:CommunicationManager;
      
      protected static var sVenueRequirements:Object;
      
      public static const PURCHASE_AVAILABILITY_UPDATE:String = "BBPurchaseAvailabilityDataUpdate";
      
      public static const VENUE_SELECT:String = "VenueSelected";
      
      public static const VIEW_VENUE_LOTS:String = "ViewVenueLots";
      
      protected static const BUILDBUY_STATE_DATA_STRING:String = "BuildBuyStateData";
      
      protected static var sCurrentLotFreeBuild:int = -1;
      
      protected static var sCurrentLotOwned:int = -1;
      
      protected static var sCurrentLotOwnedByPlayer:int = -1;
      
      protected static var sTickerObj:Object = new Object();
      
      protected static var sCurrentVenueInfo:VenueInfo = null;
      
      protected static var sCurrentBuildingType:int = -1;
      
      protected static var sRequirementsVenueInfo:VenueInfo = null;
      
      protected static var sGigInfo:GigInfo = null;
      
      public function BuildBuyStateData()
      {
         super();
      }
      
      public static function AddListeners(param1:CommunicationManager) : void
      {
         param1.AddMessageListener("GameStateChanged",HandleGameStateChange,BUILDBUY_STATE_DATA_STRING);
         param1.AddMessageListener("GameStateLoadComplete",HandleGameStateLoadComplete,BUILDBUY_STATE_DATA_STRING);
         param1.AddMessageListener("UpdateHouseholdMoney",HandleUpdateAvailableFunds,BUILDBUY_STATE_DATA_STRING);
         param1.AddMessageListener("BBHighestWallUpdate",HandleHighestWallUpdate,BUILDBUY_STATE_DATA_STRING);
         param1.AddMessageListener("BBUpdateFoundationHeight",HandleUpdateFoundationHeight,BUILDBUY_STATE_DATA_STRING);
         param1.AddMessageListener("BBHighestLevelWithBlocksUpdate",HandleHighestLevelWithBlocksUpdate,BUILDBUY_STATE_DATA_STRING);
         param1.AddMessageListener("BBHighestBlockLevelUpdate",HandleHighestLevelWithBlocksUpdate,BUILDBUY_STATE_DATA_STRING);
         param1.AddMessageListener("BBRefreshVenueData",HandleRefreshVenueData,BUILDBUY_STATE_DATA_STRING);
         param1.AddMessageListener("BBUpdateMannequinCount",HandleUpdateMannequinCount,BUILDBUY_STATE_DATA_STRING);
         param1.AddMessageListener("BusinessFundsUpdate",HandleBusinessFundsUpdate,BUILDBUY_STATE_DATA_STRING);
         sCommunicationManager = param1;
      }
      
      public static function ClearStaticData() : void
      {
         sCurrentLotFreeBuild = -1;
         sCurrentLotOwned = -1;
         sCurrentLotOwnedByPlayer = -1;
         sbIsLotEditable = null;
         sAvailabilityData = null;
         sCurrentVenueInfo = null;
         sRequirementsVenueInfo = null;
         sCurrentBuildingType = -1;
         sVenueRequirements = null;
         sGigInfo = null;
      }
      
      public static function get CurrentVenueInfo() : VenueInfo
      {
         var _loc1_:Object = null;
         var _loc2_:Object = null;
         if(sCurrentVenueInfo == null)
         {
            _loc1_ = CommunicationManager.CallGameService("BBGetCurrentVenue",null);
            if(!_loc1_ || !("venueKey" in _loc1_))
            {
               return null;
            }
            _loc2_ = CommunicationManager.CallGameService("BBGetVenueInfo",{"venueKey":_loc1_.venueKey as String});
            if(!_loc2_)
            {
               return null;
            }
            sCurrentVenueInfo = new VenueInfo(_loc2_);
         }
         return sCurrentVenueInfo;
      }
      
      public static function get RequirementsVenueInfo() : VenueInfo
      {
         var _loc1_:Object = null;
         var _loc2_:Object = null;
         if(sRequirementsVenueInfo == null)
         {
            _loc1_ = CommunicationManager.CallGameService("BBGetRequirementsVenue");
            if(!_loc1_ || !("venueKey" in _loc1_))
            {
               return null;
            }
            _loc2_ = CommunicationManager.CallGameService("BBGetVenueInfo",{"venueKey":_loc1_.venueKey as String});
            if(!_loc2_)
            {
               return null;
            }
            sRequirementsVenueInfo = new VenueInfo(_loc2_);
         }
         return sRequirementsVenueInfo;
      }
      
      public static function get CurrentLotFreeBuild() : Boolean
      {
         if(sCurrentLotFreeBuild == -1)
         {
            if(CommunicationManager.CallGameService("BBIsLotFreeBuild") as Boolean)
            {
               sCurrentLotFreeBuild = 1;
            }
            else
            {
               sCurrentLotFreeBuild = 0;
            }
         }
         return sCurrentLotFreeBuild == 1;
      }
      
      public static function get IsLotOwned() : Boolean
      {
         if(sCurrentLotOwned == -1)
         {
            if(CommunicationManager.CallGameService("BBIsLotOwned") as Boolean)
            {
               sCurrentLotOwned = 1;
            }
            else
            {
               sCurrentLotOwned = 0;
            }
         }
         return sCurrentLotOwned == 1;
      }
      
      public static function get IsLotOwnedByPlayer() : Boolean
      {
         if(sCurrentLotOwnedByPlayer == -1)
         {
            if(CommunicationManager.CallGameService("BBIsLotOwnedByPlayer") as Boolean)
            {
               sCurrentLotOwnedByPlayer = 1;
            }
            else
            {
               sCurrentLotOwnedByPlayer = 0;
            }
         }
         return sCurrentLotOwnedByPlayer == 1;
      }
      
      public static function get IsLotEditable() : Boolean
      {
         var _loc1_:Object = null;
         if(sbIsLotEditable == null)
         {
            _loc1_ = CommunicationManager.CallGameService("IsLotEditable");
            if(_loc1_)
            {
               sbIsLotEditable = true;
            }
            else
            {
               sbIsLotEditable = false;
            }
         }
         return Boolean(sbIsLotEditable);
      }
      
      public static function get CurrentBuildingType() : int
      {
         if(sCurrentBuildingType == -1)
         {
            sCurrentBuildingType = CommunicationManager.CallGameService("BBGetBuildingType") as int;
         }
         return sCurrentBuildingType;
      }
      
      public static function get PurchaseAvailability() : PurchaseAvailabilityData
      {
         var _loc1_:PurchaseAvailabilityData = null;
         var _loc2_:HouseholdData = null;
         var _loc3_:String = null;
         var _loc4_:BusinessData = null;
         var _loc5_:VenueInfo = null;
         if(sAvailabilityData == null)
         {
            _loc1_ = new PurchaseAvailabilityData();
            _loc2_ = new HouseholdData(CommunicationManager.CallGameService("GetFamilyInfo",null,true));
            _loc3_ = CommunicationManager.CallGameService("BBGetCurrentZoneId",null,true) as String;
            _loc4_ = new BusinessData(CommunicationManager.CallGameService("GetBusinessDataWithZoneId",_loc3_));
            _loc5_ = CurrentVenueInfo;
            if(IsLotOwnedByPlayer && (Boolean(_loc5_) && Boolean(!_loc5_.IsResidentialLot)))
            {
               if(_loc4_)
               {
                  _loc1_.availableFunds = _loc4_.funds;
               }
               else
               {
                  _loc1_.availableFunds = 0;
               }
            }
            else
            {
               _loc1_.availableFunds = _loc2_.familyFunds;
            }
            _loc1_.bWorldBuilder = CommunicationManager.CallGameService("IsWorldbuilder",null) as Boolean;
            _loc1_.bFreeBuild = CurrentLotFreeBuild || Boolean(GetGigInfo());
            _loc1_.highestLevelWithBlocks = CommunicationManager.CallGameService("BBGetMaxLevelWithBlocks",null) as int;
            _loc1_.highestWallHeight = CommunicationManager.CallGameService("BBGetMaxWallHeight",null) as int;
            _loc1_.highestLeveLHeight = CommunicationManager.CallGameService("BBGetMaxLevelHeight",null) as int;
            _loc1_.foundationHeight = CommunicationManager.CallGameService("BBGetFoundationHeight",null) as Number;
            _loc1_.mannequinExcessCount = CommunicationManager.CallGameService("BBGetMannequinExcessCount") as int;
            sAvailabilityData = _loc1_;
         }
         return sAvailabilityData;
      }
      
      public static function GetCurrentVenueRequirements(param1:Boolean = false) : *
      {
         var _loc2_:VenueInfo = null;
         if(sVenueRequirements == null || param1)
         {
            _loc2_ = CurrentVenueInfo;
            if(_loc2_)
            {
               sVenueRequirements = CommunicationManager.CallGameService("BBGetVenueRequirements",{"venueKey":_loc2_.tagKey});
            }
         }
         return sVenueRequirements;
      }
      
      public static function GetGigInfo(param1:Boolean = false) : GigInfo
      {
         var _loc2_:VenueInfo = null;
         var _loc3_:Object = null;
         var _loc4_:Array = null;
         if(sGigInfo == null || param1)
         {
            _loc2_ = CurrentVenueInfo;
            if(_loc2_)
            {
               _loc3_ = GetCurrentVenueRequirements(param1);
               if(Boolean(_loc3_) && "lot_build_buy_gig_infos" in _loc3_)
               {
                  _loc4_ = _loc3_["lot_build_buy_gig_infos"] as Array;
                  if(_loc4_.length > 0)
                  {
                     sGigInfo = new GigInfo(_loc4_[0].gig_info);
                  }
               }
            }
         }
         return sGigInfo;
      }
      
      protected static function SendAvailabilityUpdateMessage() : void
      {
         if(Ticker.Has(sTickerObj))
         {
            return;
         }
         Ticker.Add(sTickerObj,1,BuildBuyStateData.HandleAvailabilityTicker);
      }
      
      protected static function HandleAvailabilityTicker(param1:TickerEvent) : void
      {
         sCommunicationManager.SendUIMessage(PURCHASE_AVAILABILITY_UPDATE,null);
      }
      
      protected static function HandleGameStateChange(param1:Object) : void
      {
         ClearStaticData();
      }
      
      protected static function HandleGameStateLoadComplete(param1:Object) : void
      {
         sCurrentVenueInfo = null;
         sCommunicationManager.SendUIMessage("BBVenueInfoUpdate",null);
      }
      
      protected static function HandleUpdateAvailableFunds(param1:SetMoney) : void
      {
         if(param1.reason == SetMoney.REASON_UNDEFINED || sAvailabilityData == null || sAvailabilityData.availableFunds == param1.currentSimoleons || IsLotOwnedByPlayer && CurrentVenueInfo.IsRetailLot)
         {
            return;
         }
         sAvailabilityData.availableFunds = param1.currentSimoleons;
         SendAvailabilityUpdateMessage();
      }
      
      protected static function HandleHighestLevelWithBlocksUpdate(param1:int) : void
      {
         if(Boolean(sAvailabilityData) && sAvailabilityData.highestLevelWithBlocks != param1)
         {
            sAvailabilityData.highestLevelWithBlocks = param1;
            SendAvailabilityUpdateMessage();
         }
      }
      
      protected static function HandleHighestWallUpdate(param1:int) : void
      {
         if(sAvailabilityData)
         {
            sAvailabilityData.highestLeveLHeight = CommunicationManager.CallGameService("BBGetMaxLevelHeight",null) as int;
            sAvailabilityData.highestLevelWithBlocks = CommunicationManager.CallGameService("BBGetMaxLevelWithBlocks",null) as int;
            sAvailabilityData.highestWallHeight = param1;
            SendAvailabilityUpdateMessage();
         }
      }
      
      protected static function HandleUpdateFoundationHeight(param1:Number) : void
      {
         if(!sAvailabilityData)
         {
            sAvailabilityData = PurchaseAvailability;
            SendAvailabilityUpdateMessage();
            return;
         }
         if(sAvailabilityData.foundationHeight != param1)
         {
            sAvailabilityData.foundationHeight = param1;
            SendAvailabilityUpdateMessage();
         }
      }
      
      protected static function HandleRefreshVenueData(param1:Object = null) : void
      {
         sCurrentVenueInfo = null;
         sCommunicationManager.SendUIMessage("BBVenueInfoUpdate",null);
      }
      
      protected static function HandleUpdateMannequinCount(param1:int) : void
      {
         if(sAvailabilityData)
         {
            sAvailabilityData.mannequinExcessCount = param1;
            SendAvailabilityUpdateMessage();
         }
      }
      
      protected static function HandleBusinessFundsUpdate(param1:Object) : void
      {
         if(!(IsLotOwnedByPlayer || !CurrentVenueInfo.IsResidentialLot))
         {
            return;
         }
         PurchaseAvailability.availableFunds = param1.available_funds as int;
         SendAvailabilityUpdateMessage();
      }
   }
}

