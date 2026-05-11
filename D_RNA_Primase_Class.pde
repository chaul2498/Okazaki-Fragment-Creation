class Primase{
  //FIELDS
  
  //Details about the enzyme:
  RBehaviour activity; //possible activities of the helicase -- for more details see C - Helicase Behaviour.
  
  //Positional Information:
  PVector Position, Velocity;
  int Speed, ChangeCountdown; //speed of the enzyme's motion, tracks frames until the helicase can perform an action again (change of direction or splitting of nucleotides)
  
  //Relationship with other objects:
  int StrandLocation; //the current nucleotide on the strand being split
  Nucleotide TargetNucleotide; //the strand which the helicase has attached to
  Nucleotide CarriedNucleotide; //the nucleotide to be carried by the primase.
    
  //CONSTRUCTOR
  
  Primase (int x, int y, int speed) {
    
    this.Position = new PVector(x,y);
    this.Speed = speed;
    this.Velocity = changedirection(this.Speed);
    this.ChangeCountdown = 0;
    this.activity = RBehaviour.Idle;
  }
  
  //METHODS
  
  void drawMe() {
    fill(100);
    circle(this.Position.x - 10, this.Position.y, 20);
  }//close drawMe() method
 
  void move() {
    this.Position.add(this.Velocity);
    
    if(this.activity == RBehaviour.Searching) { //Behaviour while searching for a RNA primer
      this.Velocity = headTowards(this.Position, this.CarriedNucleotide.Position, this.Speed); //Velocity is set to toward the target primer
      if(dist(this.Position.x, this.Position.y, this.CarriedNucleotide.Position.x, this.CarriedNucleotide.Position.y) < 3) { //When it reaches the target primer,
        this.CarriedNucleotide.Position = this.Position; //The primer's position is bound to the primase
        this.CarriedNucleotide.Velocity = new PVector(0,0); //The primer is stopped from moving
        this.CarriedNucleotide.Speed = 0;
        this.activity = RBehaviour.Carrying; //The primase's activity is changed to 'carrying',
        this.Velocity = headTowards(this.Position, this.TargetNucleotide.Position, this.Speed); //and heads toward where the primer should be attached.
      } 
    }//close searching behaviour
    
    else if(this.activity == RBehaviour.Carrying) { //Behaviour while carrying a primer
      if(dist(this.Position.x, this.Position.y, this.TargetNucleotide.Position.x, this.TargetNucleotide.Position.y) < 3) { //When the primase reaches the target location,
        
        usedNucleotides.add(this.CarriedNucleotide); //the primer is added to the list of used primers/nucleotides so that it cannot be moved again,
        
        Nucleotide temp = new Nucleotide(this.CarriedNucleotide.type); //a 'clone' version of the primer is created to be added to the daughter strand.
        
        if(this.CarriedNucleotide.type.equals("A")) {adenine.remove(0); adenine.add(new Nucleotide("A", 0, random(0,height), 1));} //the original version of the primer being carried is deleted,
        if(this.CarriedNucleotide.type.equals("T")) {thymine.remove(0); thymine.add(new Nucleotide("T", 0, random(0,height), 1));} //and a new, free-floating primer is created to replace it it.
        if(this.CarriedNucleotide.type.equals("C")) {cytosine.remove(0); cytosine.add(new Nucleotide("C", 0, random(0,height), 1));}
        if(this.CarriedNucleotide.type.equals("G")) {guanine.remove(0); guanine.add(new Nucleotide("G", 0, random(0,height), 1));}
        
        temp.Position.x = 5 + this.TargetNucleotide.StrandLocation * 15; 
        temp.Position.y = this.TargetNucleotide.Position.y;
        
        if(this.TargetNucleotide.attachedStrand.Complementry) {temp.Position.y -= 20;} //if the new nucleotide is to be added to the lower (complementry) strand, its placed higher than its bondmate
        else{temp.Position.y += 20;} //otherwise, its placed lower.
                
        temp.bonded = this.TargetNucleotide; //the new nucleotide is bonded to the target nucleotide, and vice versa,
        this.TargetNucleotide.bonded = temp;
        
        this.TargetNucleotide.attachedStrand.daughterSequence.add(temp); //then, its added to the daughter sequence.
        
        this.TargetNucleotide = null; //finally, the primase's state is reset, and returned to idle.
        this.CarriedNucleotide = null;
        changedirection(this.Speed);
        this.activity = RBehaviour.Idle;
            
      }//close carrying behaviour
    }
    
    else if(this.activity == RBehaviour.Idle) {//Behaviour while idle (not searching nor carrying)
    if(freetobond.size() != 0) { //if there's a free space for a primer to be added,
      this.TargetNucleotide = freetobond.get(0); this.activity = RBehaviour.Searching; //the primase enters searching behaviour,
      if(this.TargetNucleotide.type.equals("A")) {this.CarriedNucleotide = thymine.get(0);} //and begins searching for the complement to the target nucleotide.
      if(this.TargetNucleotide.type.equals("T")) {this.CarriedNucleotide = adenine.get(0);}
      if(this.TargetNucleotide.type.equals("C")) {this.CarriedNucleotide = guanine.get(0);}
      if(this.TargetNucleotide.type.equals("G")) {this.CarriedNucleotide = cytosine.get(0);}
    
      freetobond.remove(this.TargetNucleotide); //and the target nucleotide is removed from the list to prevent two primers from searching for the same nucleotide.
        
      this.activity = RBehaviour.Searching; //finally, the primase enters searching activity.
    }//close 'free to bond' check  
      
    bounce(this.Position, this.Velocity); //otherwise, the primase takes on the standard idle activity.
    if(random(0,100) <= 4 && frameCount > this.ChangeCountdown) {
      this.Velocity = changedirection(this.Speed);
      this.ChangeCountdown = frameCount + 120;}}
    
  }//close move() method
    
  
}//close class definition
