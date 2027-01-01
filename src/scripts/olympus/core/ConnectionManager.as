package olympus.core
{
   import olympus.constants.DialogTypes;
   import olympus.constants.RequestPlayOnlineResult;
   import olympus.dialog.DialogManager;
   import olympus.errors.Assert;
   import olympus.gamepad.NavManager;
   import olympus.io.CommunicationManager;
   import olympus.localization.Keys;
   import olympus.localization.KeysConsole;
   import olympus.localization.LocKey;
   import olympus.utils.SystemUtils;
   import widgets.Dialog.constants.ConnectionDialogCustomStates;
   
   public class ConnectionManager
   {
      
      protected static var sInstance:ConnectionManager;
      
      public static const DISCONNECT_REASON_NONE:int = 0;
      
      public static const DISCONNECT_REASON_USER:int = 1;
      
      public static const DISCONNECT_REASON_ORIGIN:int = 2;
      
      public static const DISCONNECT_REASON_KILLSWITCH:int = 3;
      
      public static const DISCONNECT_REASON_AFK:int = 4;
      
      public static const NUCLEUS_ERROR_NONE:int = 0;
      
      public static const NUCLEUS_ERROR_NO_USER:int = 1;
      
      public static const NUCLEUS_ERROR_LOGIN_CANCELLED:int = 2;
      
      public static const NUCLEUS_ERROR_LOGIN_FAILURE:int = 3;
      
      public static const NUCLEUS_ERROR_FAILED_TO_GET_PERSONA:int = 4;
      
      public static const NUCLEUS_ERROR_FAILED_TO_GET_TOKEN:int = 5;
      
      protected var mConnectionRequiredFeatures:Object;
      
      protected var mOnConnectionCallback:Function;
      
      protected var mOnConnectionParam:Object;
      
      protected var mbOnlineAccessDisabled:Boolean;
      
      protected var mIsChildAccount:Boolean;
      
      protected var mDisconnectionReason:int = 0;
      
      protected var mbIsTwitterServiceQueried:Boolean = false;
      
      protected var mbIsTwitterServiceEnabled:Boolean;
      
      protected var mbConnectedToPSN:Boolean;
      
      public function ConnectionManager()
      {
         super();
         sInstance = this;
      }
      
      public static function get IsConnectionRequired() : Boolean
      {
         return sInstance.mConnectionRequiredFeatures.length > 0;
      }
      
      public static function get IsOnlineAccessDisabled() : Boolean
      {
         return sInstance.mbOnlineAccessDisabled;
      }
      
      public static function get IsChildAccount() : Boolean
      {
         return sInstance.mIsChildAccount;
      }
      
      public static function get IsConnectedToPSN() : Boolean
      {
         return sInstance.mbConnectedToPSN;
      }
      
      public static function get DisconnectionReasonCode() : int
      {
         return sInstance.mDisconnectionReason;
      }
      
      public static function get IsNucleusLoggedIn() : Boolean
      {
         if(SystemUtils.IsConsole)
         {
            return CommunicationManager.CallGameService("IsNucleusLoggedIn",null,true) as Boolean;
         }
         return true;
      }
      
      public static function set IsOnlineAccessDisabled(param1:Boolean) : void
      {
         if(!sInstance.mIsChildAccount)
         {
            sInstance.mbOnlineAccessDisabled = param1;
            if(param1)
            {
               RequestGoOffline();
            }
            else
            {
               sInstance.ShowConnectionDialog({"customState":ConnectionDialogCustomStates.CONNECTION_REQUEST});
            }
            CommunicationManager.SendUIMessage("OnlineAccessStateChanged",!param1);
         }
      }
      
      public static function IsOnlineAccessEnabledWithWarning() : Boolean
      {
         var _loc4_:Boolean = false;
         var _loc1_:Boolean = true;
         if(SystemUtils.IsConsole)
         {
            _loc4_ = !IsChildAccount && CommunicationManager.CallGameService("OptionsGetAllowConsoleGalleryAccess",null,true) as Boolean;
            _loc1_ = (_loc4_) && IsNucleusLoggedIn;
         }
         var _loc2_:String = null;
         var _loc3_:String = null;
         if(!_loc1_)
         {
            _loc2_ = Keys.REQUEST_GO_ONLINE_ERROR_TITLE.toString();
            _loc3_ = Keys.REQUEST_GO_ONLINE_ERROR_INTERNET_NOT_CONNECTED.toString();
         }
         else if(IsOnlineAccessDisabled)
         {
            _loc3_ = Keys.REQUEST_GO_ONLINE_ERROR_ONLINE_OPTION_DISABLED.toString();
         }
         if(_loc3_)
         {
            CommunicationManager.SendUIMessage("ShowDialog",{
               "type":DialogTypes.SINGLE_BUTTON,
               "title":_loc2_,
               "description":_loc3_,
               "optionOneText":Keys.GENERIC_OK.toString(),
               "widgetName":"ConnectionManager"
            });
            return false;
         }
         return true;
      }
      
      public static function get TwitterEnabled() : Boolean
      {
         return !SystemUtils.IsConsole;
      }
      
      public static function get TwitterAvailable() : Boolean
      {
         return IsTwitterServiceEnabled;
      }
      
      public static function get IsTwitterServiceEnabled() : Boolean
      {
         if(!sInstance.mbIsTwitterServiceQueried)
         {
            sInstance.mbIsTwitterServiceEnabled = CommunicationManager.CallGameService("GetIsTwitterServiceEnabled") as Boolean;
            sInstance.mbIsTwitterServiceQueried = true;
         }
         return sInstance.mbIsTwitterServiceEnabled && IsOnline;
      }
      
      public static function RequestGoOnline() : void
      {
         var _loc1_:Object = null;
         var _loc2_:LocKey = null;
         if(IsOnline)
         {
            return;
         }
         _loc1_ = CommunicationManager.CallGameService("SetOnlineStatus",true);
         var _loc3_:int = int(_loc1_);
         switch(_loc3_)
         {
            case RequestPlayOnlineResult.REQUEST_SUCCEEDED:
               break;
            case RequestPlayOnlineResult.INTERNET_NOT_CONNECTED:
               _loc2_ = Keys.REQUEST_GO_ONLINE_ERROR_INTERNET_NOT_CONNECTED;
               break;
            case RequestPlayOnlineResult.SERVICES_DISABLED:
               _loc2_ = Keys.REQUEST_GO_ONLINE_ERROR_SERVICES_DISABLED;
               break;
            case RequestPlayOnlineResult.ORIGIN_IN_OFFLINE_MODE:
               _loc2_ = Keys.REQUEST_GO_ONLINE_ERROR_ORIGIN_OFFLINE_MODE;
               break;
            case RequestPlayOnlineResult.UNDER_AGE:
               _loc2_ = Keys.REQUEST_GO_ONLINE_ERROR_ONLINE_DISABLED;
               break;
            case RequestPlayOnlineResult.ORIGIN_MANDATORY_UPDATE:
               _loc2_ = Keys.REQUEST_GO_ONLINE_ERROR_ORIGIN_MANDATORY_UPDATE;
               break;
            case RequestPlayOnlineResult.EA_ACCOUNT_NOT_LINKED:
               if(SystemUtils.IsConsole)
               {
                  _loc2_ = KeysConsole.REQUEST_GO_ONLINE_ERROR_EA_ACCOUNT_NOT_LINKED;
               }
               else
               {
                  _loc2_ = Keys.REQUEST_GO_ONLINE_ERROR_GENERIC;
                  Assert.Throw("Console related RequestPlayOnlineResult received on non-console build!");
               }
               break;
            default:
               _loc2_ = Keys.REQUEST_GO_ONLINE_ERROR_GENERIC;
         }
         if(_loc2_)
         {
            CommunicationManager.CallUIService("HideConnectionDialog",true);
            CommunicationManager.SendUIMessage("ShowDialog",{
               "type":DialogTypes.SINGLE_BUTTON,
               "title":Keys.REQUEST_GO_ONLINE_ERROR_TITLE.toString(),
               "description":_loc2_.toString(),
               "optionOneText":Keys.GENERIC_OK.toString(),
               "optionOneCallback":sInstance.OnCancelRequiredConnect
            });
         }
      }
      
      public static function RequestGoOffline() : void
      {
         if(IsOnline)
         {
            CommunicationManager.CallGameService("SetOnlineStatus",false);
         }
      }
      
      public static function get IsOnline() : Boolean
      {
         return CommunicationManager.CallGameService("GetIsOnline") as Boolean;
      }
      
      public static function get IsConnectedToOnlineServices() : Boolean
      {
         return CommunicationManager.CallGameService("GetIsConnectedToOnlineServices") as Boolean;
      }
      
      public static function get HasInternetConnection() : Boolean
      {
         return CommunicationManager.CallGameService("GetHasInternet") as Boolean;
      }
      
      public static function RequestOnlineFeature(param1:Function = null, param2:Object = null, param3:String = null) : Boolean
      {
         var _loc4_:ConnectionManager = null;
         if(IsOnline)
         {
            return true;
         }
         if(!IsOnlineAccessDisabled)
         {
            _loc4_ = sInstance;
            _loc4_.mOnConnectionCallback = param1;
            _loc4_.mOnConnectionParam = param2;
            _loc4_.ShowConnectionDialog({
               "customState":ConnectionDialogCustomStates.CONNECTION_REQUIRED,
               "OnCancelCallback":_loc4_.CancelGoOnline
            });
         }
         return false;
      }
      
      public static function RequestInternetConnection(param1:Function = null, param2:Object = null) : Boolean
      {
         if(HasInternetConnection)
         {
            return true;
         }
         sInstance.ShowConnectionDialog({
            "customState":ConnectionDialogCustomStates.INTERNET_REQUIRED,
            "OnConfirmCallback":param1,
            "OnConfirmParams":param2
         });
         return false;
      }
      
      public static function AddConnectionRequiredFeature(param1:String, param2:Function, param3:Object = null) : void
      {
         var _loc4_:Object = sInstance.mConnectionRequiredFeatures;
         if(!(param1 in _loc4_))
         {
            ++_loc4_.length;
         }
         _loc4_[param1] = {
            "Callback":param2,
            "CallbackArg":param3
         };
      }
      
      public static function RemoveConnectionRequiredFeature(param1:String) : void
      {
         var _loc2_:Object = sInstance.mConnectionRequiredFeatures;
         if(param1 in _loc2_)
         {
            delete _loc2_[param1];
            --_loc2_.length;
         }
      }
      
      public function Initialize(param1:UIManager) : void
      {
         sInstance.mConnectionRequiredFeatures = {"length":0};
         CommunicationManager.AddMessageListener("ConnectionOnline",this.OnConnectionOnline,param1);
         CommunicationManager.AddMessageListener("ConnectionOffline",this.OnConnectionOffline,param1);
         CommunicationManager.AddMessageListener("ConnectionRequestFailure",this.OnConnectionRequestFailure,param1);
         if(SystemUtils.IsConsole)
         {
            CommunicationManager.AddMessageListener("InternetDisconnected",this.HandleInternetDisconnected,param1);
         }
         this.mIsChildAccount = CommunicationManager.CallGameService("GetIsChildAccount") as Boolean;
         if(!this.mIsChildAccount)
         {
            this.mbOnlineAccessDisabled = !CommunicationManager.CallGameService("OptionsGetValue",{"name":"OnlineAccess"});
         }
         else
         {
            this.mbOnlineAccessDisabled = true;
         }
         if(SystemUtils.IsConsole)
         {
            CommunicationManager.AddMessageListener("NucleusLoginComplete",this.HandleNucleusLoginComplete,param1);
            CommunicationManager.AddMessageListener("NucleusLoginFailure",this.HandleNucleusLoginFailure,param1);
         }
         if(SystemUtils.IsPS4)
         {
            CommunicationManager.AddMessageListener("DisconnectedFromPSN",this.HandleDisconnectedFromPSN,param1);
            CommunicationManager.AddMessageListener("ReconnectedToPSN",this.HandleReconnectedToPSN,param1);
         }
      }
      
      protected function OnCancelRequiredConnect(param1:Object = null) : void
      {
         var _loc3_:String = null;
         var _loc4_:Object = null;
         var _loc2_:Object = this.mConnectionRequiredFeatures;
         _loc2_.length = 0;
         for(_loc3_ in _loc2_)
         {
            if(_loc3_ != "length")
            {
               _loc4_ = _loc2_[_loc3_];
               delete _loc2_[_loc3_];
               _loc4_.Callback(_loc4_.CallbackArg);
            }
         }
         this.mOnConnectionCallback = null;
         this.mOnConnectionParam = null;
      }
      
      protected function OnConnectionOnline(param1:Object) : void
      {
         if(Boolean(CommunicationManager.CallUIService("HideConnectionDialog",false)) && this.mOnConnectionCallback != null)
         {
            this.mOnConnectionCallback(this.mOnConnectionParam);
            this.mOnConnectionCallback = null;
            this.mOnConnectionParam = null;
         }
         sInstance.mbIsTwitterServiceEnabled = CommunicationManager.CallGameService("GetIsTwitterServiceEnabled") as Boolean;
      }
      
      protected function OnConnectionOffline(param1:Object) : void
      {
         var _loc2_:int = 0;
         this.mDisconnectionReason = param1.reasonCode;
         if(this.mConnectionRequiredFeatures.length == 0)
         {
            if(!SystemUtils.IsConsole)
            {
               CommunicationManager.CallUIService("HideConnectionDialog",true);
            }
         }
         else if(!SystemUtils.IsConsole || HasInternetConnection)
         {
            _loc2_ = this.mDisconnectionReason == DISCONNECT_REASON_AFK ? ConnectionDialogCustomStates.RECONNECT_AFTER_AFK : ConnectionDialogCustomStates.CONNECTION_REQUIRED;
            this.ShowConnectionDialog({
               "customState":_loc2_,
               "OnCancelCallback":this.OnCancelRequiredConnect
            });
         }
         sInstance.mbIsTwitterServiceEnabled = CommunicationManager.CallGameService("GetIsTwitterServiceEnabled") as Boolean;
      }
      
      protected function OnConnectionRequestFailure(param1:Object) : void
      {
         this.ShowConnectionDialog({
            "loginResponse":int(param1),
            "OnCancelCallback":this.OnCancelRequiredConnect
         });
      }
      
      protected function HandleNucleusLoginComplete(param1:Object) : void
      {
         if(SystemUtils.IsConsole && !CommunicationManager.CallGameService("OptionsGetAllowConsoleGalleryAccess"))
         {
            return;
         }
         CommunicationManager.SendUIMessage("ShowDialog",{
            "type":DialogTypes.YES_NO,
            "title":KeysConsole.ACCOUNT_LINKED_ONLINE_SERVICES_RESTART_TITLE.toString(),
            "description":KeysConsole.ACCOUNT_LINKED_ONLINE_SERVICES_RESTART_BODY.toString(),
            "optionOneText":Keys.GENERIC_YES.toString(),
            "optionOneCallback":CommunicationManager.CallGameService,
            "optionOneParams":"ReturnToPressStart",
            "closeText":Keys.GENERIC_NO.toString()
         });
      }
      
      protected function HandleNucleusLoginFailure(param1:Object) : void
      {
         var _loc2_:int = param1["errorCode"] as int;
         if(_loc2_ == NUCLEUS_ERROR_NO_USER || _loc2_ == NUCLEUS_ERROR_LOGIN_FAILURE || _loc2_ == NUCLEUS_ERROR_FAILED_TO_GET_PERSONA || _loc2_ == NUCLEUS_ERROR_FAILED_TO_GET_TOKEN)
         {
            CommunicationManager.SendUIMessage("ShowDialog",{
               "type":DialogTypes.SINGLE_BUTTON,
               "title":KeysConsole.NUCLEUS_LOGIN_FAILURE_TITLE.toString(),
               "description":KeysConsole.NUCLEUS_LOGIN_FAILURE_BODY.toString(_loc2_.toString(16)),
               "optionOneText":Keys.GENERIC_OK.toString()
            });
         }
      }
      
      protected function HandleDisconnectedFromPSN() : void
      {
         if(this.mbConnectedToPSN)
         {
            CommunicationManager.SendUIMessage("InternetDisconnected");
         }
         this.mbConnectedToPSN = false;
      }
      
      protected function HandleReconnectedToPSN() : void
      {
         this.mbConnectedToPSN = true;
      }
      
      protected function HandleInternetDisconnected(param1:Object) : void
      {
         var _loc2_:String = null;
         if(SystemUtils.IsConsole)
         {
            DialogManager.CancelRequest("PackPreviewDialog");
            if(NavManager.Instance.CurrentWidgetName == "ExchangePackDetail")
            {
               CommunicationManager.SendUIMessage("HideExchangePackDetail");
            }
            CommunicationManager.SendUIMessage("HideExchangeSubscriptions");
            CommunicationManager.CallUIService("HideConnectionDialog",true);
            _loc2_ = SystemUtils.IsPS4 ? KeysConsole.DISCONNECTED_FROM_ACCOUNT_SERVICES_KBM_PS4.toString() : KeysConsole.DISCONNECTED_FROM_ACCOUNT_SERVICES.toString();
            CommunicationManager.SendUIMessage("ShowDialog",{
               "type":DialogTypes.SINGLE_BUTTON,
               "title":Keys.GENERIC_CAUTION.toString(),
               "description":_loc2_,
               "optionOneText":Keys.GENERIC_OK.toString(),
               "optionOneCallback":sInstance.OnCancelRequiredConnect,
               "closeCallback":sInstance.OnCancelRequiredConnect
            });
         }
      }
      
      protected function CancelGoOnline() : void
      {
         CommunicationManager.CallGameService("CancelRequestGoOnline",null);
         this.mOnConnectionCallback = null;
         this.mOnConnectionParam = null;
      }
      
      protected function ShowConnectionDialog(param1:Object) : void
      {
         CommunicationManager.SendUIMessage("ShowConnectionDialog",param1);
      }
   }
}

