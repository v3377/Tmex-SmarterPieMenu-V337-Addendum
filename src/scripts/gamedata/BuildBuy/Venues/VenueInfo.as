package gamedata.BuildBuy.Venues
{
   import gamedata.shared.ResourceKey;
   import olympus.core.OlympusObject;
   import olympus.io.CommunicationManager;
   import olympus.localization.LocKey;
   import widgets.BuildBuy.VenueConfiguration.controls.IHasVenueRequirementsData;
   import widgets.BuildBuy.VenueConfiguration.controls.VenueRequirementsData;
   import widgets.BuildBuy.VenueConfiguration.controls.VenueSettingsPanelBase;
   
   public class VenueInfo extends OlympusObject implements IHasVenueRequirementsData
   {
      
      public static const ICON_VENUE_DEFAULT:String = "0x11f282e5f2e6e91c";
      
      public static const ICON_APARTMENT:String = "0x0da939fca23436d1";
      
      public static const VENUE_PANEL_OPTIONS:uint = 1 << 0;
      
      public static const VENUE_PANEL_TIERS:uint = 1 << 1;
      
      public static const VENUE_PANEL_TRAITS:uint = 1 << 2;
      
      public var nameKey:LocKey = new LocKey();
      
      public var nameWithTierKey:LocKey = new LocKey();
      
      public var nameUnfulfilledKey:LocKey = new LocKey();
      
      public var descriptionKey:LocKey = new LocKey();
      
      public var currentTierName:LocKey = new LocKey();
      
      public var currentTierNameTwoLines:LocKey = new LocKey();
      
      public var tierBannerMaxFailText:LocKey = new LocKey();
      
      public var tierBannerMinFailText:LocKey = new LocKey();
      
      public var iconKey:ResourceKey = new ResourceKey();
      
      public var thumbnailKey:ResourceKey = new ResourceKey();
      
      public var isFulfilled:Boolean;
      
      public var hasTiers:Boolean;
      
      public var tagKey:String;
      
      public var objectList:Array = [VenueObjectInfo];
      
      public var categoryTags:Array = [uint];
      
      public var isHiddenFromBB:Boolean;
      
      public var venueType:uint;
      
      public var venueFlags:uint;
      
      public var hasSubvenues:Boolean;
      
      public var sourceVenueTagKey:String;
      
      public var venueFeatures:Array = [VenueFeatureInfo];
      
      protected var venuePanelFlags:uint;
      
      protected var venueSettingsPanel:VenueSettingsPanelBase;
      
      public var universityHousingVenueInfo:UniversityHousingVenueInfo;
      
      public function VenueInfo(param1:Object = null)
      {
         super(param1);
      }
      
      override public function ParseObject(param1:Object) : void
      {
         if(Boolean(param1) && "universityHousingVenueInfo" in param1)
         {
            this.universityHousingVenueInfo = new UniversityHousingVenueInfo();
         }
         super.ParseObject(param1);
         FixupArray(this.objectList);
         FixupArray(this.categoryTags);
         FixupArray(this.venueFeatures);
         this.SetPanelFlags();
      }
      
      public function get TagKey() : String
      {
         return this.tagKey;
      }
      
      public function get Label() : String
      {
         var _loc1_:String = null;
         if(this.isFulfilled)
         {
            if(this.currentTierName.IsValid())
            {
               return this.nameWithTierKey.toString(this.currentTierName.toString());
            }
            return this.nameKey.toString();
         }
         _loc1_ = this.nameUnfulfilledKey.toString();
         if(_loc1_.length > 0)
         {
            return _loc1_;
         }
         return this.nameKey.toString();
      }
      
      public function get IsRetailLot() : Boolean
      {
         return this.venueType == VenueTypes.RETAIL;
      }
      
      public function get IsRentalLot() : Boolean
      {
         return this.venueType == VenueTypes.RENTAL;
      }
      
      public function get IsBusinessLot() : Boolean
      {
         return this.IsRestaurant() || this.IsVetClinic();
      }
      
      public function IsRestaurant() : Boolean
      {
         return this.venueType == VenueTypes.RESTAURANT;
      }
      
      public function IsVetClinic() : Boolean
      {
         return this.venueType == VenueTypes.VET_CLINIC;
      }
      
      public function get IsResidentialLot() : Boolean
      {
         return this.venueType == VenueTypes.RESIDENTIAL;
      }
      
      public function get IsUniversityHousingLot() : Boolean
      {
         return this.venueType == VenueTypes.UNIVERSITY_HOUSING;
      }
      
      public function get VenueSettingsPanel() : VenueSettingsPanelBase
      {
         return this.venueSettingsPanel;
      }
      
      public function set VenueSettingsPanel(param1:VenueSettingsPanelBase) : void
      {
         this.venueSettingsPanel = param1;
      }
      
      public function IsVenueType(param1:uint) : Boolean
      {
         return this.venueType == param1;
      }
      
      public function IsSubVenue() : Boolean
      {
         return this.sourceVenueTagKey != null;
      }
      
      public function HasVenueFlag(param1:uint) : Boolean
      {
         return this.venueFlags & param1;
      }
      
      public function HasPanelFlag(param1:uint) : Boolean
      {
         return this.venuePanelFlags & param1;
      }
      
      protected function SetPanelFlags() : void
      {
         if(this.IsRestaurant() || this.IsVetClinic() || this.IsUniversityHousingLot)
         {
            this.venuePanelFlags |= VENUE_PANEL_OPTIONS;
         }
         if(this.hasTiers)
         {
            this.venuePanelFlags |= VENUE_PANEL_TIERS;
         }
         this.venuePanelFlags |= VENUE_PANEL_TRAITS;
      }
      
      public function HasDisplayFeatures() : Boolean
      {
         return this.venueFeatures.length > 0;
      }
      
      public function GetRequirementsData(param1:Object) : VenueRequirementsData
      {
         var _loc3_:VenueRequirementsData = null;
         var _loc4_:Array = null;
         var _loc5_:Array = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:VenueObjectInfo = null;
         var _loc9_:int = 0;
         var _loc10_:* = undefined;
         var _loc2_:Object = CommunicationManager.CallGameService("BBGetVenueRequirements",{"venueKey":this.tagKey});
         if(_loc2_)
         {
            _loc3_ = new VenueRequirementsData();
            _loc3_.IsFulfilled = _loc2_["isFulfilled"] as Boolean;
            _loc3_.IsLotFulfilled = _loc2_["isLotFulfilled"] as Boolean;
            _loc3_.CurrentTier = _loc2_["currentTier"];
            _loc3_.TierList = _loc2_["tierList"];
            _loc4_ = _loc2_["objectList"] as Array;
            _loc5_ = _loc2_["tierList"] as Array;
            _loc6_ = int(_loc4_.length);
            if(Boolean(_loc5_) && _loc5_.length > 0)
            {
               OlympusObject.ConstructArrayInPlace(_loc5_,VenueTierInfo);
            }
            if(_loc6_ > 0)
            {
               OlympusObject.ConstructArrayInPlace(_loc4_,VenueObjectInfo);
            }
            if(_loc5_)
            {
               _loc7_ = 0;
               while(_loc7_ < _loc5_.length)
               {
                  _loc8_ = _loc5_[_loc7_].venueObject;
                  _loc9_ = int(_loc2_["currentTier"]);
                  if(_loc9_ != -1)
                  {
                     _loc8_.enabled = _loc9_ == _loc7_;
                  }
                  _loc3_.TierObjectList.push(_loc8_);
                  _loc7_++;
               }
            }
            _loc7_ = 0;
            while(_loc7_ < _loc6_)
            {
               _loc10_ = _loc4_[_loc7_] as VenueObjectInfo;
               switch(_loc10_.requiredType)
               {
                  case VenueObjectInfo.VOT_LOT_REQUIRED:
                  case VenueObjectInfo.VOT_REQUIRED_MAX:
                  case VenueObjectInfo.VOT_REQUIRED:
                     _loc3_.RequiredObjectList.push(_loc10_);
                     break;
                  case VenueObjectInfo.VOT_RESTRICTION:
                     _loc3_.RestrictionList.push(_loc10_);
                     break;
                  case VenueObjectInfo.VOT_FORBIDDEN:
                     _loc3_.ForbiddenObjectList.push(_loc10_);
                     break;
                  case VenueObjectInfo.VOT_OPTIONAL:
                     _loc3_.OptionalObjectList.push(_loc10_);
               }
               _loc7_++;
            }
            return _loc3_;
         }
         return null;
      }
   }
}

