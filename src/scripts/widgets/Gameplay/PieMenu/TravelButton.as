package widgets.Gameplay.PieMenu
{
   import olympus.gui.buttons.Button;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol67")]
   public dynamic class TravelButton extends Button
   {
      
      public function TravelButton()
      {
         super();
         addFrameScript(9,this.frame10,19,this.frame20,29,this.frame30,39,this.frame40);
      }
      
      internal function frame10() : *
      {
         stop();
      }
      
      internal function frame20() : *
      {
         stop();
      }
      
      internal function frame30() : *
      {
         stop();
      }
      
      internal function frame40() : *
      {
         stop();
      }
   }
}

