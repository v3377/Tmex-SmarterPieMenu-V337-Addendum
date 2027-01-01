package olympus.objects
{
   import gamedata.shared.DefinitionGeoPair;
   import gamedata.shared.ManagerObjectId;
   import gamedata.shared.ResourceKey;
   import olympus.core.OlympusObject;
   import olympus.localization.LocKey;
   
   public class IconInfo extends OlympusObject
   {
      
      public static const CANVAS_STATE_PAINTING_CROSSSTITCH:int = 0;
      
      public static const CANVAS_STATE_PUZZLE:int = 1;
      
      public var name:LocKey;
      
      public var icon:ResourceKey = new ResourceKey();
      
      public var desc:LocKey;
      
      public var icon_object:ManagerObjectId;
      
      public var icon_object_def:DefinitionGeoPair;
      
      public var texture_id:String;
      
      public var object_instance_id:String;
      
      public var texture_effect:String;
      
      public var control_id:int;
      
      public var tooltip:LocKey;
      
      public var canvas_state_type:int;
      
      public function IconInfo(param1:Object = null)
      {
         super(param1);
      }
      
      override public function ParseObject(param1:Object) : void
      {
         if(!param1)
         {
            return;
         }
         this.icon.ParseObject(param1.icon);
         if("name" in param1)
         {
            this.name = new LocKey(param1.name);
         }
         if("desc" in param1)
         {
            this.desc = new LocKey(param1.desc);
         }
         if("icon_object" in param1)
         {
            this.icon_object = ManagerObjectId.GetValidatedManagerObjectId(param1.icon_object);
         }
         if("icon_object_def" in param1)
         {
            this.icon_object_def = new DefinitionGeoPair(param1.icon_object_def);
         }
         this.texture_id = param1["texture_id"];
         this.object_instance_id = param1["object_instance_id"];
         this.texture_effect = param1["texture_effect"];
         this.control_id = param1["control_id"];
         if("tooltip" in param1)
         {
            this.tooltip = new LocKey(param1.tooltip);
         }
         if("canvas_state_type" in param1)
         {
            this.canvas_state_type = param1.canvas_state_type;
         }
      }
      
      public function GetDesc(param1:Object = null) : String
      {
         if(Boolean(this.desc) && this.desc.IsValid())
         {
            if(param1)
            {
               return this.desc.toString(param1);
            }
            return this.desc.toString();
         }
         return "";
      }
      
      public function GetName(param1:Object = null) : String
      {
         if(Boolean(this.name) && this.name.IsValid())
         {
            if(param1)
            {
               return this.name.toString(param1);
            }
            return this.name.toString();
         }
         return "";
      }
   }
}

