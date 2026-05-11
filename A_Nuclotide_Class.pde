//** Note on Nucleotides
//In this program, the 'Nucleotide' class describes nucleotides and RNA primers as collectively the same object.
//The distinction was not necessary for what this program aims to model.

class Nucleotide{
  //FIELDS
  
  //Details about the nucleotide:
  String type; //the type of nitrogenous base ("A", "T", "C", "G")
  color colour; //the colour used for the nucleotide. Pink for adenine, green for thymine, yellow for cytosine, blue for guanine.
  
  //Positional information:
  int Speed, ChangeCountdown; //the speed of the nucleotide when free-floating, frame counter used to prevent the same action from being repeated too frequently.
  PVector Position, Velocity; //the location of the nucleotide, the velocity of the nucleotide when free-floating
  
  //Relationship with other objects:
  Strand attachedStrand; //for nucleotides in a strand, the strand it currently belongs to.
  int StrandLocation; //the location of the nucleotide when in a strand (ex. the ninth nucleotide in a strand would be StrandLocation = 9)
  
  Nucleotide bonded; //the nucleotide that it is bonded to (if bonded at all)
  
  //CONSTRUCTORS
  
  Nucleotide(String t) { //Constructor for nucleotides starting in a strand; t being the type of nitrogenous base.
    this.type = t; //the nucleotide's type is set to 't'
    
    if(this.type.equals("A")) {this.colour = color(255, 128, 189);} //and the colour is set accordingly: red for adenine,
    if(this.type.equals("T")) {this.colour = color(175, 245, 144);} //green for thymine,
    if(this.type.equals("C")) {this.colour = color(245, 225, 144);} //yellow for cytosine,
    if(this.type.equals("G")) {this.colour = color(148, 187, 255);} //blue for guanine
    
    this.Position = new PVector(); //and an empty PVector is created to store the nucleotide's location.
  }//close constructor
  
 Nucleotide(String t, float x, float y, int speed) { //Constructor for free-floating nucleotides
    this.type = t;
    
    if(this.type.equals("A")) {this.colour = color(255, 128, 189);}
    if(this.type.equals("T")) {this.colour = color(175, 245, 144);}
    if(this.type.equals("C")) {this.colour = color(245, 225, 144);}
    if(this.type.equals("G")) {this.colour = color(148, 187, 255);}
    
    this.Position = new PVector(x,y);
    this.Speed = speed;
    this.Velocity = changedirection(this.Speed);
    
  }//close constructor
  
  //METHODS
  
  void drawMe() { //draws the nucleotide
    fill(this.colour); 
    circle(this.Position.x, this.Position.y, 10);
  }//close drawMe() method
  
  void move() { //dictates nucleotide motion
    this.Position.add(this.Velocity);

    bounce(this.Position, this.Velocity); //see bounce() method for details
    
    if(random(0,100) <= 4 && frameCount > this.ChangeCountdown) { //if a 1/25 chance is passed and at least 120 frames have passed since the last instance of direction change,
      this.Velocity = changedirection(this.Speed); //the nucleotide is allowed to change direction.
      this.ChangeCountdown = frameCount + 120; //and the frame countdown is pushed to the next 120 frames.
    }//close if-check.
      
  }//close move() method

}//close class definition
