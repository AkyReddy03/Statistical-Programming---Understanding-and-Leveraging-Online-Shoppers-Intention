/* Stand-in for the PROC IMPORT of online_shoppers_intention.csv: 100 deterministic rows with the same columns */
data online_shoppers;
  length Month $4 VisitorType $17 Revenue Weekend $5;
  do i = 1 to 100;
    Administrative = mod(i*7, 9);
    Administrative_Duration = Administrative*23 + mod(i*13, 50);
    Informational = mod(i*5, 4);
    Informational_Duration = Informational*31 + mod(i*3, 20);
    ProductRelated = 3 + mod(i*11, 60);
    ProductRelated_Duration = ProductRelated*29 + mod(i*17, 90);
    BounceRates = round(mod(i*3, 20)/100, 0.001);
    ExitRates = round(0.01 + mod(i*7, 19)/100, 0.001);
    PageValues = max(0, round(mod(i*19, 41) - 22 + mod(i, 3)*2, 0.01));
    SpecialDay = (mod(i, 6) = 0)*0.6 + (mod(i, 10) = 0)*0.4;
    select (mod(i, 10));
      when (0) Month = 'Feb';
      when (1) Month = 'Mar';
      when (2) Month = 'May';
      when (3) Month = 'Jun';
      when (4) Month = 'Jul';
      when (5) Month = 'Aug';
      when (6) Month = 'Sep';
      when (7) Month = 'Oct';
      when (8) Month = 'Nov';
      otherwise Month = 'Dec';
    end;
    OperatingSystems = 1 + mod(i*3, 4);
    Browser = 1 + mod(i*5, 6);
    Region = 1 + mod(i*7, 9);
    TrafficType = 1 + mod(i*11, 8);
    if mod(i, 7) = 0 then VisitorType = 'New_Visitor';
    else if mod(i, 23) = 0 then VisitorType = 'Other';
    else VisitorType = 'Returning_Visitor';
    if mod(i, 4) = 0 then Weekend = 'TRUE'; else Weekend = 'FALSE';
    if PageValues > 8 + mod(i*5, 13) then Revenue = 'TRUE'; else Revenue = 'FALSE';
    output;
  end;
  drop i;
run;

data online_shoppers1;
  set online_shoppers;
  if Revenue = "TRUE" then Revenue_numeric = 1;
  else if Revenue = "FALSE" then Revenue_numeric = 0;
run;

proc glm data=online_shoppers1;
  class Month;
  model Revenue_numeric = Month;
run;

proc reg data=online_shoppers1;
    model Revenue_numeric = PageValues;
run;

proc reg data=online_shoppers1;
    model Revenue_numeric = Administrative;
run;

proc reg data=online_shoppers1;
    model Revenue_numeric = ProductRelated;
run;

proc reg data=online_shoppers1;
    model Revenue_numeric = Administrative Administrative_Duration Informational Informational_Duration ProductRelated ProductRelated_Duration BounceRates ExitRates PageValues SpecialDay OperatingSystems Browser Region TrafficType / selection=stepwise;
run;
