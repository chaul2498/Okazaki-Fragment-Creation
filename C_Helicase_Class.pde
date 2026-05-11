class Helicase{
  //FIELDS
  
  //Details about the enzyme:
  HBehaviour activity; //The enzyme's current activity -- for more details see C - Helicase Behaviour.

  //Positional Information
  PVector Position, Velocity, TargetLocation; //The position of the enzyme, the velocity of the enzyme
  int Speed, ChangeCountdown; //Speed of the enzyme's motion, frame counter used to prevent the same action from being repeated too frequently.
  
  //Relationship with other objects:
  Strand AttachedStrand; //The DNA strand which the helicase has attached to
  int StrandLocation; //The current nucleotide on the strand being split
  Helicase partner; //Creates a 'partner' helicase for bidirectional strand separation
  
  //CONSTRUCTORS
  
  Helicase (int x, int y, int speed) { //Constructor for primary helicase
    
    this.Position = new PVector(x,y);
    this.Speed = speed;
    this.Velocity = changedirection(this.Speed);
    this.ChangeCountdown = 0;
    this.activity = HBehaviour.Searching;
  }//close primary helicase constructor
  
  Helicase(Helicase partner) { //Constructor for 'partner' helicase -- allows for strand splitting in both directions.
    this.activity = HBehaviour.Splitting;
    this.Position  = new PVector();
    this.Position.x = partner.Position.x;
    this.Position.y = partner.Position.y;
    this.StrandLocation = partner.StrandLocation - 1;
    this.AttachedStrand = partner.AttachedStrand;
  }//close 'partner' helicase construction
  
  //METHODS
  
  void drawMe() {
    fill(100);
    rect(this.Position.x - 10, this.Position.y - 15, 20, 90);
    
    if(this.partner!=null && this.activity == HBehaviour.Splitting) {
    rect(this.partner.Position.x - 10, this.partner.Position.y - 15, 20, 90);
    }
    
  }//close drawMe() method
  
  void move() {
    this.Position.add(this.Velocity);
    
    if(this.activity == HBehaviour.Searching) {//activity when the enzyme is searching for a strand
      if(! strandsLeft()) {this.activity = HBehaviour.Idle;} //if no strands can be found, enters an idle state.
      
      else{ //otherwise:
      
      this.AttachedStrand = findStrand(); //the enzyme chooses a random strand to bond to,
      this.AttachedStrand.state = SState.splitting; //the strand enders a 'splitting' state
      this.StrandLocation = this.AttachedStrand.RepOrg; //the enzyme's is set to move toward the replication origin of the selected strand
      this.TargetLocation = this.AttachedStrand.Sequence[this.AttachedStrand.RepOrg].Position; 
      this.Velocity = headTowards(this.Position, this.TargetLocation, this.Speed); 
      this.activity = HBehaviour.FoundStrand;} //the enzyme enters its 'found strand' state
    }//close searching behaviour 
    
    else if(this.activity == HBehaviour.FoundStrand) {//activity after a strand has been found
      if(this.Position.dist(this.TargetLocation) <= 1) { //when the enzyme reaches its target location
        this.Velocity.mult(0); //its speed / velocity is set to 0 (movement during splitting is dictated in another manner, so the velocity is no longer needed)
        this.partner = new Helicase(this); //the 'partner' helicase is created
        this.activity = HBehaviour.Splitting; //the activity changes to splitting
        this.ChangeCountdown = frameCount + 10; //the change countdown is set such that the enzyme cannot begin splitting until 10 frames after it binds to a strand
        this.partner.ChangeCountdown = frameCount + 10;}
    }//close 'found strand' behaviour
    
    else if(this.activity == HBehaviour.Splitting) {//activity when splitting a strand
    
    //FOR THE ORIGINAL HELICASE (moves from left to right, 5' -> 3' on the upper strand)    
      if(this.StrandLocation < this.AttachedStrand.Length && this.ChangeCountdown == frameCount) { //if this enzyme is not at the end of the strand, and 180 frames have passed since the last instance of movenet,
      
        this.Position.x = this.AttachedStrand.Sequence[this.StrandLocation].Position.x; //the enzyme moves to the location of the next nucleotide to be split,
      
        this.AttachedStrand.Sequence[this.StrandLocation].Position.y -= 10; //the split nucleotides are moved further apart,
        this.AttachedStrand.Complement.Sequence[this.StrandLocation].Position.y += 10;
      
        this.AttachedStrand.Sequence[this.StrandLocation].bonded = null; //and unbonded.
        this.AttachedStrand.Complement.Sequence[this.StrandLocation].bonded = null;
      
        if(this.AttachedStrand.RepOrg - this.StrandLocation > -4) { //in the leading direction, the first four nucleotides split are free to have RNA primers added to them.
          freetobond.add(this.AttachedStrand.Sequence[this.StrandLocation]);}
      
        if(this.StrandLocation % 5 == 0) { //in the lagging direction, every fifth nucleotide is free to have a RNA primer added to itself.
          freetobond.add(this.AttachedStrand.Complement.Sequence[this.StrandLocation]);}
      
      
        this.StrandLocation += 1; //the enzyme is moved to the next nucleotide pair
        this.ChangeCountdown = frameCount + 180; //and the action-countdown is reset.
      }//close original helicase movement
    
      //FOR THE 'PARTNER' HELICASE -- Same procedure, generally.
      
      if(this.partner.StrandLocation >= 0 && this.partner.ChangeCountdown == frameCount) {
        this.partner.Position.x = this.AttachedStrand.Sequence[this.partner.StrandLocation].Position.x;
      
        this.AttachedStrand.Sequence[this.partner.StrandLocation].Position.y -= 10;
        this.AttachedStrand.Complement.Sequence[this.partner.StrandLocation].Position.y += 10;
      
        this.AttachedStrand.Sequence[this.partner.StrandLocation].bonded = null;
        this.AttachedStrand.Complement.Sequence[this.partner.StrandLocation].bonded = null;
      
        if(this.AttachedStrand.RepOrg > this.partner.StrandLocation && this.partner.StrandLocation > this.AttachedStrand.RepOrg - 5) {
          freetobond.add(this.AttachedStrand.Complement.Sequence[this.partner.StrandLocation]);}
      
        if(this.partner.StrandLocation % 5 == 0) {
          freetobond.add(this.AttachedStrand.Sequence[this.partner.StrandLocation]);}
      
        this.partner.StrandLocation -= 1;
        this.partner.ChangeCountdown = frameCount + 180;
      }//close partner helicase movement
      
      if(this.StrandLocation == this.AttachedStrand.Length && this.partner.StrandLocation < 0){ //when both helicases have reached their end of the strand,
        this.activity = HBehaviour.Searching; //the enzyme returns to a searching state
        this.AttachedStrand.state = SState.split; //and the strand is considered fully split
      }//close edge-check
      
    }//close splitting activity
    
    else if(this.activity == HBehaviour.Idle) { //activity when the enzyme is idle (ex. there are no more Nucleotides to split)
    bounce(this.Position, this.Velocity);
    if(random(0,100) <= 4 && frameCount > this.ChangeCountdown) {
      this.Velocity = changedirection(this.Speed);
      this.ChangeCountdown = frameCount + 180;}
    }//close idle activity
    
  }//close move() function
  
  boolean strandsLeft() { //function to check if any unsplit strands remain
  int availStrands = 0; //a varible which checks how many strands have not been split yet
    
    for(int i=0; i < qtStrands; i++) { //for as many strands there are,
      if(strands[i].state == SState.original) {availStrands+=1;} } //if the strand's state is original (i.e. unsplit, and not in the process of being split), it's counted
    
    if(availStrands == 0) {return false;} //if there are no more strands left, returns false (none available)
    else{return true;} //otherwise, returns true
  
  }//close strandsLeft() method
  
  Strand findStrand() { //function for the helicase to select a strand
    Strand returnValue; //the chosen strand
    
    int choice = int(random(0, qtStrands)); //chooses a random strand
    returnValue = strands[choice];
    
    if(returnValue.state != SState.original) { //if the chosen strand is split or being split,
      returnValue = findStrand(); //the code is run again to choose a new strand
    }
    
    return returnValue;
  }//close findStrand() method
  
}//close class definition
