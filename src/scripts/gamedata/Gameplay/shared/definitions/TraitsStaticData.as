package gamedata.Gameplay.shared.definitions
{
   import flash.utils.getDefinitionByName;
   import gamedata.shared.ResourceKey;
   import olympus.core.OlympusObject;
   import olympus.localization.LocKey;
   
   public class TraitsStaticData extends OlympusObject
   {
      
      protected static var sStaticData:Vector.<TraitsStaticData>;
      
      public static var sGetStaticDataFunc:Function;
      
      protected static var sTraitMap:Object = new Object();
      
      public var title:LocKey = new LocKey();
      
      public var description:LocKey = new LocKey();
      
      public var id:String = "0";
      
      public var icon:ResourceKey = new ResourceKey();
      
      public var cas_selected_icon:ResourceKey = new ResourceKey();
      
      public var ui_category:String;
      
      public var conflictTraits:Array = [LocKey];
      
      public var conflictingTraitIds:Array = [String];
      
      public var equipped:Boolean = false;
      
      public var type:String;
      
      public var groupId:int = 0;
      
      public var tags:Array = [String];
      
      public var trait_origin_description:LocKey = new LocKey();
      
      public var bb_filter_tags:Array = [uint];
      
      public var bb_filter_styles:Array = [ResourceKey];
      
      public function TraitsStaticData(param1:Object = null)
      {
         super(param1);
      }
      
      public static function GetStaticData(param1:String) : TraitsStaticData
      {
         var _loc2_:TraitsStaticData = sTraitMap[param1];
         if(_loc2_)
         {
            return _loc2_;
         }
         var _loc3_:Array = sGetStaticDataFunc([param1]);
         if(_loc3_[0])
         {
            _loc2_ = new TraitsStaticData(_loc3_[0]);
            sTraitMap[param1] = _loc2_;
            return _loc2_;
         }
         return null;
      }
      
      public static function SortingFunction(param1:TraitsStaticData, param2:TraitsStaticData) : Number
      {
         return param1.title.toString({"simId":"0"}).localeCompare(param2.title.toString({"simId":"0"}));
      }
      
      public static function SetStaticDataTraitConflicts(param1:Object) : void
      {
         var _loc2_:String = null;
         var _loc3_:Object = null;
         var _loc4_:Array = null;
         var _loc5_:TraitsStaticData = null;
         for(_loc2_ in param1)
         {
            _loc3_ = param1[_loc2_];
            if(_loc3_)
            {
               _loc4_ = _loc3_.conflictTraits;
               if(_loc4_)
               {
                  ConstructArrayInPlace(_loc4_,LocKey);
                  _loc5_ = GetStaticData(_loc3_.id);
                  if(_loc5_)
                  {
                     _loc5_.conflictTraits = _loc4_;
                  }
               }
            }
         }
      }
      
      public static function ClearStaticDataTraitConflicts() : void
      {
         var _loc1_:TraitsStaticData = null;
         for each(_loc1_ in sTraitMap)
         {
            _loc1_.conflictTraits = null;
         }
      }
      
      override public function ParseObject(param1:Object) : void
      {
         if(param1)
         {
            super.ParseObject(param1);
            if(!this.trait_origin_description.IsValid())
            {
               this.trait_origin_description = null;
            }
            FixupArray(this.conflictTraits);
            FixupArray(this.conflictingTraitIds);
            FixupArray(this.tags);
            FixupArray(this.bb_filter_tags);
            FixupArray(this.bb_filter_styles);
         }
      }
   }
}

