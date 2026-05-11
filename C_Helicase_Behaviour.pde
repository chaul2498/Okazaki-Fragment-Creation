enum HBehaviour { //describes the different activities helicase may do
  
  Idle, //causes the enzyme to float around; occurs when all strands have been split
  Searching, //causes the enzyme to seek out a replication origin of a strand
  FoundStrand, //moves the enzyme to the replication origin
  Splitting; //enzyme's function, splits a strand

}
