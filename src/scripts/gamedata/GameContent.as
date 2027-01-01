package gamedata
{
   import gamedata.shared.PackFilterData;
   import gamedata.shared.Species;
   import olympus.constants.Alignment;
   import olympus.controls.objects.MenuItem;
   import olympus.core.tooltip.TooltipObject;
   import olympus.io.CommunicationManager;
   import olympus.localization.Keys;
   import widgets.shared.utils.DLCTrialsUtils;
   
   public class GameContent
   {
      
      protected static var sPackReleaseOrder:Array;
      
      protected static var sPackFilterList:Vector.<PackFilterData>;
      
      public static const PACKID_RESERVED:int = 100001;
      
      public static const PACKID_KITGROUP:int = 100000;
      
      public static const PACKID_UNDEFINED:int = -1;
      
      public static const PACKID_BASE_GAME:int = 0;
      
      public static const PACKID_SP01:int = 1;
      
      public static const PACKID_GP01:int = 2;
      
      public static const PACKID_EP01:int = 3;
      
      public static const PACKID_SP02:int = 4;
      
      public static const PACKID_FP01:int = 5;
      
      public static const PACKID_GP02:int = 6;
      
      public static const PACKID_SP03:int = 7;
      
      public static const PACKID_SP04:int = 8;
      
      public static const PACKID_EP02:int = 9;
      
      public static const PACKID_GP03:int = 10;
      
      public static const PACKID_SP05:int = 11;
      
      public static const PACKID_SP06:int = 12;
      
      public static const PACKID_SP07:int = 13;
      
      public static const PACKID_SP08:int = 14;
      
      public static const PACKID_SP09:int = 15;
      
      public static const PACKID_GP04:int = 17;
      
      public static const PACKID_GP05:int = 18;
      
      public static const PACKID_GP06:int = 19;
      
      public static const PACKID_GP07:int = 20;
      
      public static const PACKID_GP08:int = 21;
      
      public static const PACKID_GP09:int = 22;
      
      public static const PACKID_EP03:int = 24;
      
      public static const PACKID_EP04:int = 25;
      
      public static const PACKID_EP05:int = 26;
      
      public static const PACKID_EP06:int = 27;
      
      public static const PACKID_EP07:int = 28;
      
      public static const PACKID_EP08:int = 29;
      
      public static const PACKID_EP09:int = 30;
      
      public static const PACKID_EP10:int = 31;
      
      public static const PACKID_SP14:int = 35;
      
      public static const PACKID_SP15:int = 36;
      
      public static const PACKID_SP22:int = 43;
      
      public static const PACKID_EP11:int = 52;
      
      public static const PACKID_EP12:int = 53;
      
      public static const PACKID_EP13:int = 54;
      
      public static const PACKID_GP11:int = 62;
      
      public static const PACKID_GP12:int = 63;
      
      public static const PACKTYPE_BASE:int = 0;
      
      public static const PACKTYPE_EXPANSION:int = 1;
      
      public static const PACKTYPE_GAME:int = 2;
      
      public static const PACKTYPE_STUFF:int = 3;
      
      public static const PACKTYPE_FREE:int = 4;
      
      public static const PACKSUBTYPE_FULL:int = 0;
      
      public static const PACKSUBTYPE_KIT:int = 1;
      
      protected static var mEntitledPacks:Object = new Object();
      
      protected static var mInstalledPacks:Object = new Object();
      
      protected static var sFullGameAuthorized:int = -1;
      
      protected static var sExchangeMetadataVersion:int = -1;
      
      public function GameContent()
      {
         super();
      }
      
      public static function get HAS_SP22() : Boolean
      {
         return IsPackAvailable(PACKID_SP22);
      }
      
      public static function get HAS_SP01() : Boolean
      {
         return IsPackAvailable(PACKID_SP01);
      }
      
      public static function get HAS_SP15() : Boolean
      {
         return IsPackAvailable(PACKID_SP15);
      }
      
      public static function get HAS_GP01() : Boolean
      {
         return IsPackAvailable(PACKID_GP01);
      }
      
      public static function get HAS_GP02() : Boolean
      {
         return IsPackAvailable(PACKID_GP02);
      }
      
      public static function get HAS_GP03() : Boolean
      {
         return IsPackAvailable(PACKID_GP03);
      }
      
      public static function get HAS_GP04() : Boolean
      {
         return IsPackAvailable(PACKID_GP04);
      }
      
      public static function get HAS_GP09() : Boolean
      {
         return IsPackAvailable(PACKID_GP09);
      }
      
      public static function get HAS_GP11() : Boolean
      {
         return IsPackAvailable(PACKID_GP11);
      }
      
      public static function get HAS_GP12() : Boolean
      {
         return IsPackAvailable(PACKID_GP12);
      }
      
      public static function get HAS_EP01() : Boolean
      {
         return IsPackAvailable(PACKID_EP01);
      }
      
      public static function get HAS_EP02() : Boolean
      {
         return IsPackAvailable(PACKID_EP02);
      }
      
      public static function get HAS_EP04() : Boolean
      {
         return IsPackAvailable(PACKID_EP04);
      }
      
      public static function get HAS_EP05() : Boolean
      {
         return IsPackAvailable(PACKID_EP05);
      }
      
      public static function get HAS_EP06() : Boolean
      {
         return IsPackAvailable(PACKID_EP06);
      }
      
      public static function get HAS_EP07() : Boolean
      {
         return IsPackAvailable(PACKID_EP07);
      }
      
      public static function get HAS_EP08() : Boolean
      {
         return IsPackAvailable(PACKID_EP08);
      }
      
      public static function get HAS_EP09() : Boolean
      {
         return IsPackAvailable(PACKID_EP09);
      }
      
      public static function get HAS_EP10() : Boolean
      {
         return IsPackAvailable(PACKID_EP10);
      }
      
      public static function get HAS_EP11() : Boolean
      {
         return IsPackAvailable(PACKID_EP11);
      }
      
      public static function get HAS_EP12() : Boolean
      {
         return IsPackAvailable(PACKID_EP12);
      }
      
      public static function get HAS_EP13() : Boolean
      {
         return IsPackAvailable(PACKID_EP13);
      }
      
      public static function IsPackAvailable(param1:int) : Boolean
      {
         return HasPackEntitlement(param1) && HasPackInstalled(param1);
      }
      
      public static function HasPackEntitlement(param1:int) : Boolean
      {
         if(!(param1 in mEntitledPacks))
         {
            mEntitledPacks[param1] = Boolean(CommunicationManager.CallGameService("HasPackEntitlement",{"packId":param1},true));
         }
         return mEntitledPacks[param1];
      }
      
      public static function HasPackInstalled(param1:int) : Boolean
      {
         if(!(param1 in mInstalledPacks))
         {
            mInstalledPacks[param1] = Boolean(CommunicationManager.CallGameService("HasPackInstalled",{"packId":param1},true));
         }
         return mInstalledPacks[param1];
      }
      
      public static function GetPackRequirement(param1:int) : int
      {
         switch(param1)
         {
            case PACKID_SP14:
               return PACKID_EP04;
            default:
               return PACKID_BASE_GAME;
         }
      }
      
      public static function GetPackPrefix(param1:int) : String
      {
         return CommunicationManager.CallGameService("GetPackPrefix",{"packId":param1}) as String;
      }
      
      public static function GetPackData(param1:int) : PackFilterData
      {
         var _loc3_:PackFilterData = null;
         var _loc2_:Vector.<PackFilterData> = GetAllPackFilterData();
         if(_loc2_)
         {
            for each(_loc3_ in _loc2_)
            {
               if(_loc3_.packId == param1)
               {
                  return _loc3_;
               }
            }
         }
         return null;
      }
      
      public static function get PackReleaseOrder() : Array
      {
         if(!sPackReleaseOrder)
         {
            sPackReleaseOrder = CommunicationManager.CallGameService("GetPackReleaseOrder") as Array;
         }
         return sPackReleaseOrder;
      }
      
      public static function GetPackTypeName(param1:int, param2:int = 0) : String
      {
         switch(param1)
         {
            case PACKTYPE_EXPANSION:
               return Keys.FILTER_PANEL_EXPANSIONPACKS.toString();
            case PACKTYPE_GAME:
               return Keys.FILTER_PANEL_GAMEPACKS.toString();
            case PACKTYPE_STUFF:
               if(param2 == PACKSUBTYPE_KIT)
               {
                  return GetSubPackTypeName(param2);
               }
               return Keys.FILTER_PANEL_STUFFPACKS.toString();
            case PACKTYPE_FREE:
               return Keys.FILTER_PANEL_FREEPACKS.toString();
            default:
               return "";
         }
      }
      
      public static function GetSubPackTypeName(param1:int) : String
      {
         switch(param1)
         {
            case PACKSUBTYPE_KIT:
               return Keys.FILTER_PANEL_KITPACKS.toString();
            default:
               return null;
         }
      }
      
      public static function GetAllPackFilterData() : Vector.<PackFilterData>
      {
         var _loc1_:Array = null;
         var _loc2_:int = 0;
         var _loc3_:Vector.<PackFilterData> = null;
         var _loc4_:int = 0;
         if(!sPackFilterList || sPackFilterList.length == 0)
         {
            _loc1_ = CommunicationManager.CallGameService("GetPackFilterData") as Array;
            if(!_loc1_ || _loc1_.length == 0)
            {
               return null;
            }
            _loc2_ = int(_loc1_.length);
            _loc3_ = new Vector.<PackFilterData>(_loc1_.length,true);
            _loc4_ = 0;
            while(_loc4_ < _loc2_)
            {
               _loc3_[_loc4_] = new PackFilterData(_loc1_[_loc4_]);
               _loc4_++;
            }
            _loc3_.sort(PackSortingFunction);
            sPackFilterList = _loc3_;
         }
         return sPackFilterList;
      }
      
      public static function GetPackFilterListWithPackTypes(param1:Boolean = false) : Array
      {
         var _loc4_:int = 0;
         var _loc5_:Object = null;
         var _loc6_:Boolean = false;
         var _loc11_:PackFilterData = null;
         var _loc2_:Vector.<PackFilterData> = GameContent.GetAllPackFilterData();
         if(!_loc2_)
         {
            return new Array();
         }
         var _loc3_:Array = new Array();
         var _loc7_:int = GameContent.PACKTYPE_BASE;
         var _loc8_:TooltipObject = new TooltipObject(null);
         _loc8_.SetText(Keys.FILTER_DISABLED_PACK_TOOLTIP.toString());
         _loc8_.VerticalAlignment = Alignment.CENTER;
         _loc8_.HorizontalAlignment = Alignment.LEFT;
         var _loc9_:int = int(_loc2_.length);
         var _loc10_:int = 0;
         while(_loc10_ < _loc9_)
         {
            _loc11_ = _loc2_[_loc10_];
            if(_loc11_.packSubType != PACKSUBTYPE_KIT)
            {
               if(_loc11_.packType > _loc7_)
               {
                  _loc7_ = _loc11_.packType;
                  if(_loc7_ == PACKTYPE_FREE)
                  {
                     _loc3_ = _loc3_.concat(GetKitPackFilterListWithTitle(param1,_loc8_));
                  }
                  _loc3_.push(new MenuItem(GameContent.GetPackTypeName(_loc7_),null,false));
               }
               _loc4_ = _loc11_.packId;
               _loc5_ = {"packId":_loc4_};
               _loc6_ = GameContent.IsPackAvailable(_loc4_);
               _loc3_.push(new MenuItem(_loc11_.title.toString(),param1 ? _loc5_ : _loc4_,_loc6_,_loc11_.icon,_loc6_ ? null : _loc8_));
            }
            _loc10_++;
         }
         return _loc3_;
      }
      
      public static function GetPackFilterMenuItemForPackId(param1:int, param2:Boolean = false) : MenuItem
      {
         var _loc4_:PackFilterData = null;
         var _loc3_:Vector.<PackFilterData> = GameContent.GetAllPackFilterData();
         for each(_loc4_ in _loc3_)
         {
            if(_loc4_.packId == param1)
            {
               return new MenuItem(_loc4_.title.toString(),param2 ? {"packId":param1} : param1,GameContent.IsPackAvailable(param1),_loc4_.icon,null);
            }
         }
         return null;
      }
      
      public static function GetKitPackFilterListWithTitle(param1:Boolean, param2:TooltipObject = null) : Array
      {
         var _loc5_:Array = null;
         var _loc6_:* = undefined;
         var _loc7_:Object = null;
         var _loc8_:Boolean = false;
         var _loc3_:Array = new Array();
         var _loc4_:Array = CommunicationManager.CallGameService("GetPackIdsOfSubType",PACKSUBTYPE_KIT) as Array;
         if((Boolean(_loc4_)) && _loc4_.length > 0)
         {
            _loc5_ = new Array();
            for each(_loc6_ in _loc4_)
            {
               if(GameContent.IsPackAvailable(_loc6_))
               {
                  _loc5_.push(_loc6_);
               }
            }
            _loc7_ = {"packIds":_loc5_};
            _loc8_ = _loc5_.length > 0;
            _loc3_.push(new MenuItem(GameContent.GetSubPackTypeName(PACKSUBTYPE_KIT),null,false));
            _loc3_.push(new MenuItem(GameContent.GetSubPackTypeName(PACKSUBTYPE_KIT),param1 ? _loc7_ : _loc7_.packIds,_loc8_,"0xd1e43927f9738366",_loc8_ ? null : param2));
         }
         return _loc3_;
      }
      
      public static function GetAllPackIds() : Array
      {
         var _loc3_:PackFilterData = null;
         var _loc1_:Vector.<PackFilterData> = GetAllPackFilterData();
         var _loc2_:Array = new Array();
         for each(_loc3_ in _loc1_)
         {
            _loc2_.push(_loc3_.packId);
         }
         return _loc2_;
      }
      
      public static function Refresh() : void
      {
         mEntitledPacks = new Object();
         mInstalledPacks = new Object();
         sPackFilterList = null;
         sPackReleaseOrder = null;
         sExchangeMetadataVersion = -1;
         sFullGameAuthorized = -1;
      }
      
      public static function GetCurrentExchangeMetadataVersion() : int
      {
         if(sExchangeMetadataVersion == -1)
         {
            sExchangeMetadataVersion = CommunicationManager.CallGameService("GetExchangeMetadataVersion") as int;
         }
         return sExchangeMetadataVersion;
      }
      
      public static function IsGameFullVersion() : Boolean
      {
         var _loc1_:Boolean = false;
         if(sFullGameAuthorized == -1)
         {
            _loc1_ = CommunicationManager.CallGameService("GetIsFullGameAuthorized",null,true) as Boolean;
            sFullGameAuthorized = _loc1_ ? 1 : 0;
         }
         return sFullGameAuthorized == 1;
      }
      
      public static function IsSpeciesAvailable(param1:uint) : Boolean
      {
         switch(param1)
         {
            case Species.TYPE_CAT:
            case Species.TYPE_DOG:
            case Species.TYPE_SMALLDOG:
               return HAS_EP04;
            case Species.TYPE_NONE:
            case Species.TYPE_HUMAN:
               return true;
            default:
               return false;
         }
      }
      
      public static function PackSortingFunction(param1:Object, param2:Object) : Number
      {
         if(param1 is PackFilterData && param2 is PackFilterData)
         {
            if(param1.packType != param2.packType)
            {
               return param1.packType - param2.packType;
            }
            if(param1.packSubType != param2.packSubType)
            {
               return param1.packSubType - param2.packSubType;
            }
         }
         var _loc3_:int = GameContent.PackReleaseOrder.indexOf(int(param1.packId));
         var _loc4_:int = GameContent.PackReleaseOrder.indexOf(int(param2.packId));
         return _loc3_ - _loc4_;
      }
      
      public static function PackSortingTrialFirstFunction(param1:Object, param2:Object) : Number
      {
         var _loc3_:int = 0;
         if(DLCTrialsUtils.IsFreeTrial())
         {
            _loc3_ = DLCTrialsUtils.GetFreeTrialPackId();
            if(param1.packId == _loc3_)
            {
               return -1;
            }
            if(param2.packId == _loc3_)
            {
               return 1;
            }
         }
         return PackSortingFunction(param1,param2);
      }
      
      public static function GetPackIDFromName(param1:String) : int
      {
         var _loc2_:String = "PACKID_" + param1;
         if(_loc2_ in GameContent)
         {
            return int(GameContent[_loc2_]);
         }
         return PACKID_UNDEFINED;
      }
   }
}

