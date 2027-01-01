package gamedata.Gameplay.SituationHUD
{
   import gamedata.Gameplay.SituationDisplay.SituationJobAssignment;
   import gamedata.Gameplay.SituationDisplay.SituationLevelUpdate;
   import gamedata.Gameplay.SituationDisplay.SituationMeterData;
   import gamedata.shared.GameClockTime;
   import gamedata.shared.ResourceKey;
   import olympus.core.OlympusObject;
   import olympus.localization.LocKey;
   import olympus.objects.IconInfo;
   
   public class SituationStart extends OlympusObject
   {
      
      public static const SITUATION_USERFACING_TYPE_SOCIAL_EVENT:int = 0;
      
      public static const SITUATION_USERFACING_TYPE_CAREER_EVENT:int = 1;
      
      public static const SITUATION_USERFACING_TYPE_VET_EVENT:int = 2;
      
      public static const SITUATION_USERFACING_TYPE_HOLIDAY_EVENT:int = 3;
      
      public static const SITUATION_USERFACING_TYPE_ACTING_EVENT:int = 4;
      
      public static const SITUATION_USERFACING_TYPE_MOTHER_PLANT_EVENT:int = 5;
      
      public static const SITUATION_USERFACING_TYPE_UNIVERSITY_HOUSING_KICK_OUT_EVENT:* = 6;
      
      public static const SITUATION_DISPLAY_FLAG_SHOW_TIMER:uint = 1 << 0;
      
      public static const SITUATION_DISPLAY_FLAG_SHOW_GOALS:uint = 1 << 1;
      
      public static const SITUATION_DISPLAY_FLAG_SHOW_SCORE_BAR:uint = 1 << 2;
      
      public static const SITUATION_DISPLAY_FLAG_SHOW_END_TIME:uint = 1 << 3;
      
      public static const SITUATION_DISPLAY_FLAG_STAT_BASED:uint = 1 << 4;
      
      public static const SITUATION_DISPLAY_STYLE_DEFAULT:int = 0;
      
      public static const SITUATION_DISPLAY_STYLE_HAUNTED:int = 1;
      
      public static const DISPLAY_TYPE_NORMAL:int = 0;
      
      public static const DISPLAY_TYPE_VET:int = 1;
      
      public static const DISPLAY_TYPE_SIM:int = 2;
      
      public static const DISPLAY_TYPE_SCENARIO:int = 3;
      
      public static const DISPLAY_TYPE_ACTIVITY:int = 4;
      
      public static const LABEL_SITUATION_DISPLAY_STYLE_DEFAULT:String = "default";
      
      public static const LABEL_SITUATION_DISPLAY_STYLE_HAUNTED:String = "haunted";
      
      public var score:uint;
      
      public var icon_info:IconInfo = new IconInfo();
      
      public var end_time:GameClockTime = new GameClockTime();
      
      public var current_level:SituationLevelUpdate = new SituationLevelUpdate();
      
      public var sim_jobs:Array = [SituationJobAssignment];
      
      public var start_time:GameClockTime = new GameClockTime();
      
      public var start_audio_sting:ResourceKey = new ResourceKey();
      
      public var scoring_enabled:Boolean = true;
      
      public var is_active_career:Boolean;
      
      public var has_stayed_late:Boolean;
      
      public var meter_data:Array = [SituationMeterData];
      
      public var display_type:int;
      
      public var linked_sim_id:String;
      
      public var force_goals_enabled:Boolean;
      
      public var user_facing_type:int;
      
      public var situation_id:String;
      
      public var allow_non_prestige_events:Boolean;
      
      public var display_priority:uint;
      
      public var background_audio:ResourceKey = new ResourceKey();
      
      public var situation_display_flags:uint = 0;
      
      public var situation_display_style:uint = 0;
      
      public var situation_end_time_string:LocKey = new LocKey();
      
      public var cancel_tooltip_override:LocKey = new LocKey();
      
      public var current_time:GameClockTime = new GameClockTime();
      
      public function SituationStart(param1:Object = null)
      {
         super(param1);
      }
      
      protected static function GetDefaultPriority(param1:Object) : int
      {
         switch(param1.display_type)
         {
            case SituationStart.DISPLAY_TYPE_SCENARIO:
               return 0;
            case SituationStart.DISPLAY_TYPE_SIM:
               return 1;
            case SituationStart.DISPLAY_TYPE_ACTIVITY:
               return 2;
            case SituationStart.DISPLAY_TYPE_NORMAL:
               return 3;
            case SituationStart.DISPLAY_TYPE_VET:
               return 4;
            default:
               return 0;
         }
      }
      
      public static function SituationSortingFunction(param1:Object, param2:Object) : Number
      {
         if(GetDefaultPriority(param1) < GetDefaultPriority(param2))
         {
            return 1;
         }
         return -1;
      }
      
      public static function GetLabelFromSituationDisplayStyle(param1:uint) : String
      {
         switch(param1)
         {
            case SituationStart.SITUATION_DISPLAY_STYLE_HAUNTED:
               return LABEL_SITUATION_DISPLAY_STYLE_HAUNTED;
            default:
               return LABEL_SITUATION_DISPLAY_STYLE_DEFAULT;
         }
      }
      
      override public function ParseObject(param1:Object) : void
      {
         super.ParseObject(param1);
         if(!param1 || !("end_time" in param1))
         {
            this.end_time = null;
         }
         if(!param1 || !("start_time" in param1))
         {
            this.start_time = null;
         }
         if(!param1 || !("current_time" in param1))
         {
            this.current_time = null;
         }
         if(!param1 || !("display_type" in param1))
         {
            this.display_type = 0;
         }
         if(!param1 || !("background_audio" in param1))
         {
            this.background_audio = null;
         }
         if(!this.situation_end_time_string.IsValid())
         {
            this.situation_end_time_string = null;
         }
         if(!this.cancel_tooltip_override.IsValid())
         {
            this.cancel_tooltip_override = null;
         }
         FixupArray(this.sim_jobs);
         FixupArray(this.meter_data);
      }
      
      public function IsParticipant(param1:String) : Boolean
      {
         if(this.GetSimJob(param1))
         {
            return true;
         }
         return false;
      }
      
      public function GetSimJob(param1:String) : SituationJobAssignment
      {
         var _loc2_:SituationJobAssignment = null;
         for each(_loc2_ in this.sim_jobs)
         {
            if(_loc2_.sim_id == param1)
            {
               return _loc2_;
            }
         }
         return null;
      }
      
      public function IsCareerEventSituationType() : Boolean
      {
         switch(this.user_facing_type)
         {
            case SituationStart.SITUATION_USERFACING_TYPE_CAREER_EVENT:
            case SituationStart.SITUATION_USERFACING_TYPE_ACTING_EVENT:
               return true;
            default:
               return false;
         }
      }
      
      public function HasDisplayFlag(param1:uint) : *
      {
         return this.situation_display_flags & param1;
      }
   }
}

