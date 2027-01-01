package gamedata.Gameplay.Clubs
{
   import gamedata.Gameplay.Clubs.constants.ClubCriteriaCategory;
   import olympus.core.OlympusObject;
   import olympus.localization.LocKey;
   
   public class ClubCriteria extends OlympusObject
   {
      
      public static const TOOLTIP_MAX_INFOS:int = 10;
      
      public var category:uint;
      
      public var criteria_infos:Array = [ClubCriteriaInfo];
      
      public var multi_select:Boolean = false;
      
      public var criteria_id:uint;
      
      public var mbActiveSimFailed:Boolean = false;
      
      public function ClubCriteria(param1:Object = null)
      {
         super(param1);
      }
      
      override public function ParseObject(param1:Object) : void
      {
         super.ParseObject(param1);
         FixupArray(this.criteria_infos);
      }
      
      public function GetTooltipText(param1:Boolean = false) : Object
      {
         var _loc2_:String = null;
         var _loc3_:LocKey = null;
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:ClubCriteriaInfo = null;
         if(this.criteria_infos.length > 0)
         {
            if(this.multi_select)
            {
               _loc4_ = new Array();
               _loc5_ = int(this.criteria_infos.length);
               _loc6_ = 0;
               while(_loc6_ < _loc5_ && _loc6_ < TOOLTIP_MAX_INFOS)
               {
                  _loc7_ = this.criteria_infos[_loc6_] as ClubCriteriaInfo;
                  _loc4_.push(_loc7_.GetTooltipDisplayName(param1));
                  _loc6_++;
               }
               if(param1)
               {
                  return _loc4_;
               }
               _loc2_ = _loc4_.join(", ");
            }
            else
            {
               _loc2_ = (this.criteria_infos[0] as ClubCriteriaInfo).GetTooltipDisplayName(param1);
            }
            _loc3_ = ClubCriteriaCategory.GetCategoryTooltipLocKey(this.category,param1);
            if(_loc3_)
            {
               return _loc3_.toString(_loc2_);
            }
         }
         return "";
      }
      
      public function ToObject() : Object
      {
         var _loc1_:Object = new Object();
         _loc1_["category"] = this.category;
         _loc1_["criteria_id"] = this.criteria_id;
         _loc1_["multi_select"] = this.multi_select;
         var _loc2_:* = this.criteria_infos.length;
         var _loc3_:Array = new Array(_loc2_);
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_)
         {
            _loc3_[_loc4_] = (this.criteria_infos[_loc4_] as ClubCriteriaInfo).ToObject();
            _loc4_++;
         }
         _loc1_["criteria_infos"] = _loc3_;
         return _loc1_;
      }
   }
}

