package gamedata.shared
{
   import gamedata.Gameplay.shared.SimTraitsInfo;
   import gamedata.Gameplay.shared.definitions.TraitsStaticData;
   
   public class SimPreferencesData
   {
      
      internal var traitLikes:Vector.<TraitsStaticData>;
      
      internal var traitDislikes:Vector.<TraitsStaticData>;
      
      public function SimPreferencesData(param1:Vector.<TraitsStaticData>, param2:Vector.<TraitsStaticData>)
      {
         super();
         this.traitLikes = param1;
         this.traitDislikes = param2;
      }
      
      public static function FromAllTraitIds(param1:Array) : SimPreferencesData
      {
         var _loc4_:String = null;
         var _loc5_:TraitsStaticData = null;
         var _loc2_:Vector.<TraitsStaticData> = new Vector.<TraitsStaticData>();
         var _loc3_:Vector.<TraitsStaticData> = new Vector.<TraitsStaticData>();
         for each(_loc4_ in param1)
         {
            _loc5_ = TraitsStaticData.GetStaticData(_loc4_);
            if(_loc5_)
            {
               if(_loc5_.type == SimTraitsInfo.TRAIT_LIKE)
               {
                  _loc2_.push(_loc5_);
               }
               else if(_loc5_.type == SimTraitsInfo.TRAIT_DISLIKE)
               {
                  _loc3_.push(_loc5_);
               }
            }
         }
         return new SimPreferencesData(_loc2_,_loc3_);
      }
      
      public static function FromLikeDislikeTraitIds(param1:Array, param2:Array) : SimPreferencesData
      {
         var _loc5_:String = null;
         var _loc6_:TraitsStaticData = null;
         var _loc3_:Vector.<TraitsStaticData> = new Vector.<TraitsStaticData>();
         var _loc4_:Vector.<TraitsStaticData> = new Vector.<TraitsStaticData>();
         for each(_loc5_ in param1)
         {
            _loc6_ = TraitsStaticData.GetStaticData(_loc5_);
            if(_loc6_)
            {
               _loc3_.push(_loc6_);
            }
         }
         for each(_loc5_ in param2)
         {
            _loc6_ = TraitsStaticData.GetStaticData(_loc5_);
            if(_loc6_)
            {
               _loc4_.push(_loc6_);
            }
         }
         return new SimPreferencesData(_loc3_,_loc4_);
      }
      
      public function get TraitLikes() : Vector.<TraitsStaticData>
      {
         return this.traitLikes;
      }
      
      public function get TraitDislikes() : Vector.<TraitsStaticData>
      {
         return this.traitDislikes;
      }
      
      public function get HasPreferences() : Boolean
      {
         return this.HasLikes || this.HasDislikes;
      }
      
      public function get HasLikes() : Boolean
      {
         return this.traitLikes.length > 0;
      }
      
      public function get HasDislikes() : Boolean
      {
         return this.traitDislikes.length > 0;
      }
   }
}

