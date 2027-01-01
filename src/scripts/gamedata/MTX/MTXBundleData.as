package gamedata.MTX
{
   import olympus.core.OlympusObject;
   import olympus.io.CommunicationManager;
   import olympus.localization.LocKey;
   import olympus.utils.DateUtils;
   
   public class MTXBundleData extends OlympusObject
   {
      
      public static const STATUS_READY:int = 0;
      
      public static const STATUS_DOWNLOADING:int = 1;
      
      public static const STATUS_INSTALL_REQUIRED:int = 2;
      
      public static const STATUS_INSTALLING:int = 3;
      
      public static const STATUS_RESTART_REQUIRED:int = 4;
      
      public static const STATUS_UNKNOWN:int = 5;
      
      public static const STATUS_WAITING:int = 6;
      
      public static const STATUS_QUEUED:int = 7;
      
      public static const VIEWED_STATE_INVALID:int = 0;
      
      public static const VIEWED_STATE_NEW:int = 1;
      
      public static const VIEWED_STATE_CELEBRATED:int = 2;
      
      public static const VIEWED_STATE_USED:int = 4;
      
      public static const VIEWED_STATE_ALL:int = 255;
      
      public static const BUNDLE_TYPE_PREMIUM:int = 1;
      
      public static const BUNDLE_TYPE_EP:int = 100;
      
      public static const BUNDLE_TYPE_GP:int = 200;
      
      public static const BUNDLE_TYPE_SP:int = 300;
      
      public static const BUNDLE_TYPE_KIT:int = 350;
      
      public static const BUNDLE_TYPE_OTHER:int = 400;
      
      public static const BUNDLE_TYPE_CUSTOM:int = 10000;
      
      public static const TRIAL_STATUS_NONE:int = 0;
      
      public static const TRIAL_STATUS_NOT_SUPPORTED:int = 1;
      
      public static const TRIAL_STATUS_NOT_ENTITLED:int = 2;
      
      public static const TRIAL_STATUS_NOT_MOUNTED:int = 3;
      
      public static const TRIAL_STATUS_ACTIVE:int = 4;
      
      public var bundleId:String;
      
      public var name:LocKey = new LocKey();
      
      public var description:LocKey = new LocKey();
      
      public var currentPrice:String;
      
      public var originalPrice:String;
      
      public var discountPercent:Number;
      
      public var isDiscounted:Boolean;
      
      public var isFree:Boolean;
      
      public var isPreorder:Boolean;
      
      public var isPurchasable:Boolean;
      
      public var isOwned:Boolean;
      
      public var isInstalled:Boolean;
      
      public var usedItemIdList:Array = [String];
      
      public var piwUrl:String;
      
      public var packId:int = -1;
      
      public var downloadDate:Date = DateUtils.DateDST();
      
      public var downloadDateString:String;
      
      public var bundleType:int;
      
      public var bundleStatus:int = -1;
      
      public var isTrial:Boolean = false;
      
      public var trialTerminateDate:Date = DateUtils.DateDST();
      
      public var trialStatus:int;
      
      public var exchangeItemType:uint;
      
      public var mbSelected:Boolean;
      
      public var isViewed:Boolean;
      
      public var sortOrder:int = -1;
      
      public function MTXBundleData(param1:Object = null)
      {
         super(param1);
      }
      
      public static function Sort(param1:MTXBundleData, param2:MTXBundleData) : int
      {
         if(param1.bundleType == param2.bundleType)
         {
            return param2.packId - param1.packId;
         }
         return param1.bundleType - param2.bundleType;
      }
      
      public static function GetBundleDataByPackId(param1:int) : MTXBundleData
      {
         var _loc2_:Object = CommunicationManager.CallGameService("GetBundleData",{"packId":param1});
         if(_loc2_)
         {
            return new MTXBundleData(_loc2_);
         }
         return null;
      }
      
      override public function ParseObject(param1:Object) : void
      {
         super.ParseObject(param1);
         FixupArray(this.usedItemIdList);
      }
      
      public function get DiscountPercent() : int
      {
         return Math.round(this.discountPercent);
      }
      
      public function get IsDownloading() : Boolean
      {
         return this.bundleStatus == STATUS_DOWNLOADING;
      }
      
      public function get IsInstalling() : Boolean
      {
         return this.bundleStatus == STATUS_INSTALLING;
      }
      
      public function get NeedsRestart() : Boolean
      {
         return this.bundleStatus == STATUS_RESTART_REQUIRED;
      }
      
      public function get IsOwnedFull() : Boolean
      {
         if(this.isTrial)
         {
            return this.isOwned && this.trialStatus == TRIAL_STATUS_NOT_ENTITLED;
         }
         return this.isOwned;
      }
      
      public function get IsOwnedTrial() : Boolean
      {
         if(this.isTrial)
         {
            return this.isOwned && this.trialStatus >= TRIAL_STATUS_NOT_MOUNTED;
         }
         return false;
      }
      
      public function Clone() : MTXBundleData
      {
         var _loc1_:MTXBundleData = new MTXBundleData();
         _loc1_.bundleId = this.bundleId;
         _loc1_.name = this.name;
         _loc1_.description = this.description;
         _loc1_.currentPrice = this.currentPrice;
         _loc1_.originalPrice = this.originalPrice;
         _loc1_.discountPercent = this.discountPercent;
         _loc1_.isDiscounted = this.isDiscounted;
         _loc1_.isFree = this.isFree;
         _loc1_.isPreorder = this.isPreorder;
         _loc1_.isPurchasable = this.isPurchasable;
         _loc1_.isOwned = this.isOwned;
         _loc1_.isInstalled = this.isInstalled;
         _loc1_.usedItemIdList = this.usedItemIdList.concat();
         _loc1_.piwUrl = this.piwUrl;
         _loc1_.packId = this.packId;
         _loc1_.downloadDate = this.downloadDate;
         _loc1_.downloadDateString = this.downloadDateString;
         _loc1_.bundleType = this.bundleType;
         _loc1_.bundleStatus = this.bundleStatus;
         _loc1_.isTrial = this.isTrial;
         _loc1_.trialTerminateDate = this.trialTerminateDate;
         _loc1_.trialStatus = this.trialStatus;
         return _loc1_;
      }
   }
}

