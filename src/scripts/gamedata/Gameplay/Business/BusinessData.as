package gamedata.Gameplay.Business
{
   import gamedata.shared.GameClockTime;
   import gamedata.shared.ResourceKey;
   import olympus.core.OlympusObject;
   
   public class BusinessData extends OlympusObject
   {
      
      public static const INVALID_TYPE:int = 0;
      
      public static const RETAIL_TYPE:int = 1;
      
      public static const RESTAURANT_TYPE:int = 2;
      
      public static const VET_TYPE:int = 3;
      
      public var name:String;
      
      public var zone_id:String;
      
      public var is_open:Boolean;
      
      public var icon:ResourceKey = new ResourceKey();
      
      public var funds:int;
      
      public var review_data:ReviewData = new ReviewData();
      
      public var net_profit:int;
      
      public var markup_chosen:Number = 0;
      
      public var daily_items_sold:uint;
      
      public var daily_outgoing_costs:uint;
      
      public var time_opened:uint;
      
      public var daily_customers_served:uint;
      
      public var minimum_employee_requirements_met:Boolean;
      
      public var timeOpened:GameClockTime = new GameClockTime();
      
      public var restaurant_data:RestaurantBusinessData = new RestaurantBusinessData();
      
      public var retail_data:RetailBusinessData = new RetailBusinessData();
      
      public var vet_clinic_data:VetClinicBusinessData = new VetClinicBusinessData();
      
      public function BusinessData(param1:Object = null)
      {
         super(param1);
      }
      
      override public function ParseObject(param1:Object) : void
      {
         super.ParseObject(param1);
         if(!("restaurant_data" in param1))
         {
            this.restaurant_data = null;
         }
         if(!("retail_data" in param1))
         {
            this.retail_data = null;
         }
         if(!("vet_clinic_data" in param1))
         {
            this.vet_clinic_data = null;
         }
      }
      
      public function GetBusinessType() : int
      {
         if(this.retail_data != null)
         {
            return RETAIL_TYPE;
         }
         if(this.restaurant_data != null)
         {
            return RESTAURANT_TYPE;
         }
         if(this.vet_clinic_data != null)
         {
            return VET_TYPE;
         }
         return INVALID_TYPE;
      }
   }
}

