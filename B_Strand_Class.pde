class Strand{
  //FIELDS
  
  //Details about the strand:
  int Length, RepOrg; //the strand location of this strand's replication origin (a real strand might have multiple, but strands will only have one for this model.)
  Nucleotide[] Sequence; //the strand's nucleotide sequence
  ArrayList<Nucleotide> daughterSequence; //the sequence of a daughter strand -- it needs to be an array list, since it's of variable length compared to a template strand.
  
  SState state; //check tab B - Strand State for details
  
  Boolean Complementry; //Used to check if this is the original or complement

  //Positional information:
  int Location; //the strand's position on the y-axis.
  float firstx, RepOrgx, lastx, xleading, xlagging; //positional variables used in the creation of labels
  
  //Relationship with other objects
  Strand Complement, Daughter, Parent; //the strand's complement, a strand's daughter strand, a strand's parent stand
  
  //CONSTRUCTORS
  
  Strand(int len, int location) { //Constructor for the primary strand
  
    this.Complementry = false; //this strand is the original, thus 'Complementry' is set false.
    this.Length = len;  //sets the length of the strand
    this.Location = location; //sets the y-coordinate position of the strand
    this.RepOrg = int(random(len/4,3*len/4)); //Creates a replication origin at a random nucleotide pair (within a range, to prevent the replication origin from being too close to the edges of the screen)

    
    this.Sequence = new Nucleotide[this.Length]; //Creates an empty array to hold the nucleotides
    
    this.Daughter = new Strand(this,false); //creates the two portions of the daughter strand -- the leading and lagging halves.

    for(int i=0; i<len; i++){  //Sequence generation
      Nucleotide temp; //Create temporary Nucleotide 'temp'
      String type; //Create temporary type 'type'
      
      int choice = int(random(1,5)); //Generates random int 1 - 5; choice 1 is adenine, choice 2 is thymine, choice 3 is cytosine, choice 4 (or 5, which should only occur very rarely is guanine)
      if(choice == 1) {type = "A";} 
      else if(choice == 2) {type = "T";}
      else if(choice == 3) {type = "C";}
      else {type = "G";}
      
      temp = new Nucleotide(type); //'temp' is set to a new nucleotide with the aforementioned generated type
      
      temp.Position.x = 5 + i * 15; //The x-coord. of the nucleotide 
      temp.Position.y = this.Location; //The y-coord. of the nucleotide
      
      temp.attachedStrand = this.Daughter;
      
      temp.StrandLocation = i;
            
      Sequence[i] = temp; //Adds the nucleotide to the sequence
    }//Close sequence generation
    
    this.state = SState.original;
    
    this.Complement = new Strand(this); //creates for itself a complementary strand (see below)
    
    this.firstx = this.Sequence[0].Position.x; //sets the position for each element of the label
    this.RepOrgx = this.Sequence[this.RepOrg].Position.x;
    this.lastx = this.Sequence[this.Length - 1].Position.x;
        
    this.xleading = RepOrgx + (lastx - RepOrgx)/2; 
    this.xlagging = RepOrgx - (RepOrgx - firstx)/2;
    
  }//Close constructor for original strand
  
  Strand(Strand c) { //Constructor for the compliment (functions near-identical to the constructor of the original, except where specified)
    this.Complementry = true;
  
    this.Length = c.Length; 
  
    this.Complement = c; //Set each other to be the other's compliment
    c.Complement = this;
    
    this.Location = this.Complement.Location + 60; //sets its location to be lower than the original strand  
    
    this.Daughter = new Strand(this,true);
    
    this.Daughter.Location -= 10;
    
    this.Sequence = new Nucleotide[this.Length]; 
    
    for(int i=0; i < this.Length; i++) { //creates the complementary sequence to the original strand
     
      Nucleotide newly; //create temporary Nucleotide 'newly' to be newly added to the sequence
      String type = ""; //creates temporary type 'type' to act as the to-be-generated nucleotide's type
      
      Nucleotide orig = this.Complement.Sequence[i];  //create temporary Nucleotide 'orig' to track a nucleotide in the original sequence
      String temp = orig.type; //creates temporary type 'temp' to store the type of a nucleotide in the original strand

      
      if(temp.equals("A")) {type = "T";} //the new nucleotide will always have the pair to the original strand's current nucleotide
      else if(temp.equals("T")) {type = "A";}
      else if(temp.equals("C")) {type = "G";}
      else if(temp.equals("G")) {type = "C";}
      
      newly = new Nucleotide(type);
      
      newly.Position.x = orig.Position.x;
      newly.Position.y = this.Location;
      
      newly.bonded = orig; //bonds the original nucleotide and the new nucleotide to eachother
      orig.bonded = newly;
      
      newly.StrandLocation = i;
      
      newly.attachedStrand = this.Daughter;
      
      this.Sequence[i] = newly; //adds the new nucleotide to the sequence
    }//Close sequence generation
    
    this.state = SState.original;
    
  } //close constructor for the compliment of a strand
  
  Strand(Strand p, boolean c) {//constructor for the daughter strands - essentially just the creation of an empty arraylist.
    
    this.Complementry = c;
    
    this.Parent = p;
        
    this.daughterSequence = new ArrayList();
    
  }
  
  
  //methods
  
  void drawTemplateStrand(Strand s) { //method to draw the two template strands
    for(Nucleotide n : s.Sequence) { //for as many nucleotides there are in the sequence,
      if(n.bonded != null) { //if bonded, draws a line connecting the nucleotide to its bondmate
        line(n.Position.x, n.Position.y, n.bonded.Position.x, n.bonded.Position.y);
      }
      line(n.Position.x, n.Position.y, n.Position.x + 10, n.Position.y); //connects the nucleotide to the one in front
      n.drawMe(); //then, draws the nucleotide
    }
    
    if(label) { //if labeling is enabled,
      
      if(! s.Complementry) { //labels are only drawn by the original strand
        fill(255);
        float firsty = s.Sequence[0].Position.y;
        float complementfirsty = s.Complement.Sequence[0].Position.y;
      
        float RepOrgy = s.Sequence[s.RepOrg].Position.y;
        float complementRepOrgy = s.Complement.Sequence[s.RepOrg].Position.y;
        
        float lasty = s.Sequence[s.Length - 1].Position.y;
        float complementlasty = s.Complement.Sequence[s.Length - 1].Position.y;
      
        text("3'", this.firstx, firsty - 10); //writes the labels for the original strand
        text("5'", this.lastx, lasty - 10);
        text("RepOrg",  this.RepOrgx, RepOrgy - 15);
        line(this.RepOrgx, RepOrgy - 15, RepOrgx, RepOrgy);
        
        text("Template for Leading", this.xleading, RepOrgy - 15);
        text("Template for Lagging", this.xlagging, RepOrgy - 15);
        
        text("5'", this.firstx, complementfirsty + 15); //writes the labels for the complementry strand
        text("3'", this.lastx, complementlasty + 15);
        text("RepOrg",  this.RepOrgx, complementRepOrgy + 20);
        
        text("Template for Lagging", this.xleading, complementRepOrgy + 20);
        text("Template for Leading", this.xlagging, complementRepOrgy + 20);
      }
      
    } //close label definition
    
  }//close drawTemplateStrand() method
  
  void drawDaughterStrand(Strand s) {//method to draw the daughter strands (functions near-identical to the template strands, but modified for arraylists instead of arrays)
    if(s.daughterSequence.size() > 0) {
      for(int i = 0; i < s.daughterSequence.size(); i++) {
        s.daughterSequence.get(i).drawMe();
      }
    }//close if-clause  
  }
  
  void drawMe() {
    
    stroke(255); //sets stroke to white
    
    this.drawTemplateStrand(this);
    this.drawTemplateStrand(this.Complement);
    
    this.drawDaughterStrand(this.Daughter);
    this.drawDaughterStrand(this.Complement.Daughter);
    
  }//close drawme function
  
}//close class definition
