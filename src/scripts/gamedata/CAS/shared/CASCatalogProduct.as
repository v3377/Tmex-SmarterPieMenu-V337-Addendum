package gamedata.CAS.shared
{
   import gamedata.MTX.constants.MTXState;
   import gamedata.shared.SimAgeTypes;
   import gamedata.shared.SimGenderTypes;
   import gamedata.shared.Species;
   import olympus.core.OlympusObject;
   import olympus.data.SelectableArrayDataFeed;
   import olympus.io.CommunicationManager;
   import olympus.localization.LocKey;
   import olympus.resources.IImageContainer;
   import widgets.CAS.constants.CASBodyType;
   import widgets.shared.data.ColorSwatchDataArray;
   
   public class CASCatalogProduct extends OlympusObject
   {
      
      public var data_id:String;
      
      public var title:LocKey = new LocKey();
      
      public var description:LocKey = new LocKey();
      
      public var lockedTooltip:LocKey = new LocKey();
      
      public var image:String;
      
      public var body_type:uint;
      
      public var menu_state:int;
      
      public var groupId:int = 0;
      
      public var packId:int;
      
      public var is_modded:Boolean = false;
      
      public var is_reward:Boolean = false;
      
      public var is_new_reward:Boolean = false;
      
      public var mtxState:int;
      
      public var buff_id:String;
      
      public var gender:int = 1;
      
      public var age:uint = 0;
      
      public var species:uint = 0;
      
      public var variation_id:String;
      
      protected var mVariation:CASCatalogProduct;
      
      protected var mBaseVariationsData:ColorSwatchDataArray;
      
      public function CASCatalogProduct(param1:Object = null)
      {
         super(param1);
         this.groupId = param1["body_type"];
      }
      
      override public function ParseObject(param1:Object) : void
      {
         var _loc2_:String = null;
         var _loc3_:CASCatalogProduct = null;
         super.ParseObject(param1);
         if(Boolean(param1) && "variation_id" in param1)
         {
            _loc2_ = param1["variation_id"];
            if(_loc2_ != null)
            {
               delete param1["variation_id"];
               _loc3_ = this.mVariation = new CASCatalogProduct(param1);
               _loc3_.data_id = _loc2_;
               this.variation_id = null;
            }
         }
      }
      
      public function LoadThumbnail(param1:IImageContainer, param2:Boolean = false, param3:String = null, param4:String = null, param5:Boolean = true) : void
      {
         var _loc7_:String = null;
         var _loc8_:uint = 0;
         var _loc9_:uint = 0;
         var _loc6_:CASCatalogProduct = this.GetVariation();
         if(_loc6_.image == null)
         {
            if(!param3)
            {
               param3 = "c";
            }
            if(!param4)
            {
               param4 = "l";
            }
            _loc7_ = "thumbs/cas/" + param3 + "_" + _loc6_.data_id + "_" + param4;
            if(!param2)
            {
               _loc7_ += SimGenderTypes.IsFemale(_loc6_.gender) ? "_f" : "_m";
            }
            if(!param5)
            {
               _loc7_ += "_";
               _loc8_ = _loc6_.age;
               switch(_loc8_)
               {
                  case SimAgeTypes.BABY:
                     _loc7_ += "b";
                     break;
                  case SimAgeTypes.TODDLER:
                     _loc7_ += "p";
                     break;
                  case SimAgeTypes.CHILD:
                     _loc7_ += "c";
                     break;
                  case SimAgeTypes.TEEN:
                     _loc7_ += "t";
                     break;
                  case SimAgeTypes.YOUNGADULT:
                     _loc7_ += "y";
                     break;
                  case SimAgeTypes.ADULT:
                     _loc7_ += "a";
                     break;
                  case SimAgeTypes.ELDER:
                     _loc7_ += "e";
                     break;
                  default:
                     _loc7_ += "u";
               }
               _loc9_ = _loc6_.species;
               switch(_loc9_)
               {
                  case Species.TYPE_DOG:
                     _loc7_ += "d";
                     break;
                  case Species.TYPE_SMALLDOG:
                     _loc7_ += "l";
                     break;
                  case Species.TYPE_CAT:
                     _loc7_ += "c";
                     break;
                  default:
                     _loc7_ += "u";
               }
            }
            _loc6_.image = _loc7_;
         }
         param1.LoadImage(_loc6_.image);
      }
      
      public function IsUnviewed() : Boolean
      {
         return this.is_new_reward || this.mtxState == MTXState.UNLOCKED_NEW;
      }
      
      public function SetViewed() : void
      {
         this.is_new_reward = false;
         if(this.mtxState == MTXState.UNLOCKED_NEW)
         {
            this.mtxState = MTXState.UNLOCKED;
         }
      }
      
      public function IsMTX() : Boolean
      {
         return this.mtxState == MTXState.UNLOCKED || this.mtxState == MTXState.UNLOCKED_NEW;
      }
      
      public function IsLocked() : Boolean
      {
         return this.lockedTooltip.IsValid();
      }
      
      public function GetColorSwatchArray(param1:Array = null, param2:Boolean = false) : ColorSwatchDataArray
      {
         var _loc3_:ColorSwatchDataArray = null;
         if(param1 == null)
         {
            if(this.mBaseVariationsData == null || param2)
            {
               this.mBaseVariationsData = new ColorSwatchDataArray(CommunicationManager.CallGameService("GetCatalogColorFamilies",this.data_id));
            }
            _loc3_ = this.mBaseVariationsData;
         }
         else
         {
            _loc3_ = new ColorSwatchDataArray(CommunicationManager.CallGameService("GetCatalogColorFamilies",{
               "base":this.data_id,
               "tags":param1
            }));
         }
         return _loc3_;
      }
      
      public function GetColorSwatchDataFeed(param1:Array = null, param2:Boolean = false) : SelectableArrayDataFeed
      {
         var _loc3_:ColorSwatchDataArray = this.GetColorSwatchArray(param1,param2);
         var _loc4_:SelectableArrayDataFeed = new SelectableArrayDataFeed();
         if(_loc3_)
         {
            _loc4_.AddItemsFromIterable(_loc3_.mItems);
         }
         return _loc4_;
      }
      
      public function SetVariation(param1:CASCatalogProduct) : void
      {
         if(param1 == null || param1.data_id == this.data_id)
         {
            this.mVariation = null;
         }
         else
         {
            this.mVariation = param1;
         }
      }
      
      public function GetVariation() : CASCatalogProduct
      {
         if(this.mVariation)
         {
            return this.mVariation;
         }
         return this;
      }
      
      public function MatchesBaseOrVariationId(param1:String) : Boolean
      {
         if(Boolean(this.mVariation) && this.mVariation.data_id == param1)
         {
            return true;
         }
         return this.data_id == param1;
      }
      
      public function AllowsCreatingColorShiftVariations() : Boolean
      {
         return this.body_type == CASBodyType.LIPSTICK || this.body_type == CASBodyType.EYESHADOW || this.body_type == CASBodyType.EYELINER || this.body_type == CASBodyType.BLUSH || this.body_type == CASBodyType.COSTUMEMAKEUP;
      }
   }
}

