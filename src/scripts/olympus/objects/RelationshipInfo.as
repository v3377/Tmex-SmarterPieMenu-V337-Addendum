package olympus.objects
{
   import gamedata.BuildBuy.shared.CatalogProduct;
   import gamedata.Gameplay.shared.SimTraitsInfo;
   import gamedata.Gameplay.shared.definitions.TraitsStaticData;
   import gamedata.shared.ManagerObjectId;
   import gamedata.shared.ResourceKey;
   import olympus.core.OlympusObject;
   import olympus.io.CommunicationManager;
   import olympus.localization.Keys;
   import olympus.localization.LocKey;
   
   public class RelationshipInfo extends OlympusObject
   {
      
      protected static const ENGAGED_REL_BIT_ID:* = "15816";
      
      public var relBitIcons:Array = [RelationshipBitInfo];
      
      public var relTracks:Array = [RelationshipTrackInfo];
      
      public var sentimentTracks:Array = [RelationshipTrackInfo];
      
      public var traitBitIcons:Array = [uint];
      
      public var nonTrackedBitIcons:Array = [RelationshipBitInfo];
      
      public var targetFirstName:String;
      
      public var targetLastName:String;
      
      public var targetPersona:String;
      
      public var targetId:String;
      
      public var targetAge:int;
      
      public var targetGender:int;
      
      public var targetSpecies:uint;
      
      public var creatureType:int;
      
      public var targetCatalogId:String;
      
      public var targetManagerId:int;
      
      public var targetIconOverride:IconInfo = new IconInfo();
      
      public var actorFirstName:String;
      
      public var actorLastName:String;
      
      public var actorId:String;
      
      public var actorSpecies:uint;
      
      public var actorPersona:String;
      
      public var relHandshakeBit:Array = [RelationshipBitInfo];
      
      public var targetSpouseId:String;
      
      public var numTargetTraits:uint;
      
      public var knownCareerTrackIds:Array = [String];
      
      public var knownMajorId:String;
      
      public var knowsRomanticPreference:Boolean;
      
      public var knowsWoohooPreference:Boolean;
      
      public var knownRomanticGenders:Array = [int];
      
      public var knownWoohooGenders:Array = [int];
      
      public var knownExploringSexuality:Boolean;
      
      public var compatibilityLevel:int;
      
      public var compatibilityIcon:ResourceKey = new ResourceKey();
      
      public var compatibilitySmallIcon:ResourceKey = new ResourceKey();
      
      public var compatibilityName:LocKey = new LocKey();
      
      public var compatibilityDesc:LocKey = new LocKey();
      
      public var displayOrder:String;
      
      public var isTargetAlive:Boolean = true;
      
      public var hasNewSentiments:Boolean = false;
      
      public var targetName:String;
      
      public function RelationshipInfo(param1:Object = null)
      {
         super(param1);
      }
      
      public static function SortRelationshipTracks(param1:RelationshipTrackInfo, param2:RelationshipTrackInfo) : int
      {
         return param1.track_pop_up_priority - param2.track_pop_up_priority;
      }
      
      override public function ParseObject(param1:Object) : void
      {
         var _loc3_:RelationshipTrackInfo = null;
         var _loc4_:ObjectMetadata = null;
         var _loc5_:Object = null;
         var _loc6_:CatalogProduct = null;
         super.ParseObject(param1);
         if(!("targetIconOverride" in param1) || !param1.targetIconOverride)
         {
            this.targetIconOverride = null;
         }
         if(!("compatibilityIcon" in param1) || !param1.compatibilityIcon)
         {
            this.compatibilityIcon = null;
         }
         if(!("compatibilitySmallIcon" in param1) || !param1.compatibilitySmallIcon)
         {
            this.compatibilitySmallIcon = null;
         }
         if(!("compatibilityName" in param1) || !param1.compatibilityName)
         {
            this.compatibilityName = null;
         }
         if(!("compatibilityDesc" in param1) || !param1.compatibilityDesc)
         {
            this.compatibilityDesc = null;
         }
         this.nonTrackedBitIcons = this.relBitIcons;
         if(this.IsSimRelationship())
         {
            this.targetName = Keys.GENERIC_SIM_NAME.toString({"simId":this.targetId});
         }
         else if(this.IsObjectRelationship())
         {
            if(this.targetCatalogId == this.targetId)
            {
               this.targetName = Keys.GENERIC_SIM_NAME.toString({"simId":this.targetId});
            }
            else
            {
               if(Boolean(this.targetIconOverride) && Boolean(this.targetIconOverride.name) && this.targetIconOverride.name.IsValid())
               {
                  this.targetName = this.targetIconOverride.name.toString();
               }
               else
               {
                  _loc4_ = new ObjectMetadata(CommunicationManager.CallGameService("GetObjectMetadata",this.targetId));
                  if(_loc4_.custom_name)
                  {
                     this.targetName = _loc4_.custom_name;
                  }
                  else if(Boolean(this.targetCatalogId) && this.targetCatalogId != this.targetId)
                  {
                     _loc5_ = CommunicationManager.CallGameService("GetCatalogProduct",{"defId":this.targetCatalogId});
                     _loc6_ = new CatalogProduct(_loc5_);
                     this.targetName = _loc6_.Name;
                  }
                  if(_loc4_.creature_type)
                  {
                     this.creatureType = _loc4_.creature_type;
                  }
               }
               this.targetFirstName = this.targetName;
               this.targetLastName = "";
            }
         }
         FixupArray(this.traitBitIcons);
         if(!param1)
         {
            this.isTargetAlive = true;
         }
         FixupArray(this.knownCareerTrackIds);
         FixupArray(this.relTracks);
         FixupArray(this.sentimentTracks);
         var _loc2_:Array = [{"simId":this.actorId},{"simId":this.targetId}];
         for each(_loc3_ in this.sentimentTracks)
         {
            _loc3_.track_bit.description = _loc3_.track_bit.description.Clone(_loc2_);
            _loc3_.track_bit.name = _loc3_.track_bit.name.Clone(_loc2_);
            _loc3_.archetype_name = _loc3_.archetype_name.Clone(_loc2_);
         }
         FixupArray(this.knownRomanticGenders);
         FixupArray(this.knownWoohooGenders);
      }
      
      public function HasBitsInRelInfo(param1:Array) : Boolean
      {
         var _loc2_:String = null;
         var _loc3_:RelationshipBitInfo = null;
         var _loc4_:RelationshipTrackInfo = null;
         for each(_loc2_ in param1)
         {
            for each(_loc3_ in this.nonTrackedBitIcons)
            {
               if(_loc3_.bitId == _loc2_ && !_loc3_.IsBitExpired())
               {
                  return true;
               }
            }
            for each(_loc4_ in this.relTracks)
            {
               if(_loc4_.track_bit.bitId == _loc2_ && !_loc3_.IsBitExpired())
               {
                  return true;
               }
            }
         }
         return false;
      }
      
      public function HasNewSentiment(param1:RelationshipInfo) : Boolean
      {
         var _loc2_:RelationshipTrackInfo = null;
         var _loc3_:Boolean = false;
         var _loc4_:RelationshipTrackInfo = null;
         if(this.sentimentTracks.length > param1.sentimentTracks.length)
         {
            return true;
         }
         for each(_loc2_ in this.sentimentTracks)
         {
            _loc3_ = false;
            for each(_loc4_ in param1.sentimentTracks)
            {
               if(_loc2_.track_id == _loc4_.track_id)
               {
                  _loc3_ = true;
                  break;
               }
            }
            if(!_loc3_)
            {
               return true;
            }
         }
         return false;
      }
      
      public function GetKnowledgeForTraitsOfType(param1:String) : Array
      {
         var _loc4_:String = null;
         var _loc5_:int = 0;
         var _loc6_:Array = null;
         var _loc7_:TraitsStaticData = null;
         var _loc8_:* = 0;
         var _loc2_:uint = 0;
         if(param1 == SimTraitsInfo.TRAIT_PERSONALITY)
         {
            _loc2_ = this.numTargetTraits;
         }
         else
         {
            _loc6_ = CommunicationManager.CallGameService("GetFilteredSimTraitInfo",{
               "simId":this.targetId,
               "traitType":param1,
               "uiCategory":SimTraitsInfo.TRAIT_UI_CATEGORY_PERSONALITY
            }) as Array;
            _loc2_ = _loc6_.length;
         }
         var _loc3_:Array = new Array();
         for each(_loc4_ in this.traitBitIcons)
         {
            _loc7_ = TraitsStaticData.GetStaticData(_loc4_);
            if(_loc7_.type == param1)
            {
               _loc3_.push(_loc7_);
            }
         }
         _loc5_ = int(_loc3_.length);
         if(_loc5_ > 0)
         {
            _loc8_ = int(_loc2_ - _loc5_);
            while(_loc8_-- > 0)
            {
               _loc3_.push(null);
            }
         }
         return _loc3_;
      }
      
      public function IsSimRelationship() : Boolean
      {
         return this.targetManagerId == ManagerObjectId.MGR_SIM_INFO;
      }
      
      public function IsObjectRelationship() : Boolean
      {
         return this.targetManagerId == ManagerObjectId.MGR_OBJECT;
      }
      
      public function IsEngaged() : Boolean
      {
         return this.HasBitsInRelInfo([ENGAGED_REL_BIT_ID]);
      }
      
      public function IsEngagedOrMarried() : Boolean
      {
         if(Boolean(this.targetSpouseId) && this.targetSpouseId == this.actorId)
         {
            return true;
         }
         return this.IsEngaged();
      }
   }
}

