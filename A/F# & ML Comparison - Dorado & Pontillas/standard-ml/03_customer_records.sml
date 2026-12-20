structure Customers =
struct
  type customer = {id:int, name:string, email:string option, purchase:Int32.int}
  exception InvalidCustomer of string
  fun blank text = List.all Char.isSpace (String.explode text)
  fun validate ({id,name,email,purchase}:customer) =
    if id <= 0 then raise InvalidCustomer "ID must be positive"
    else if blank name then raise InvalidCustomer "Name must not be blank"
    else if purchase < 0 then raise InvalidCustomer "Purchase must not be negative"
    else case email of
      NONE => ()
    | SOME address => if blank address then raise InvalidCustomer "Present email must not be blank" else ()
  fun emailText NONE = "Missing"
    | emailText (SOME address) = address
  fun total rows = List.foldl (fn ({purchase,...}:customer, sum) => sum + purchase) (0:Int32.int) rows
  fun summarize threshold (rows:customer list) =
    let
      (* Reject invalid records before calculating totals. *)
      val _ = List.app validate rows
      val selected = List.filter (fn {purchase,...}:customer => purchase >= threshold) rows
      val missingCount = List.foldl
        (fn ({email,...}:customer, count) =>
          case email of NONE => count + 1 | SOME _ => count) 0 rows
    in {count=List.length rows, missing=missingCount, total=total rows,
        selected=selected, filteredTotal=total selected} end
  val customers : customer list =
    [{id=101,name="Alice",email=SOME "alice@example.com",purchase=1500},
     {id=102,name="Ben",email=NONE,purchase=2500},
     {id=103,name="Carla",email=SOME "carla@example.com",purchase=800},
     {id=104,name="David",email=NONE,purchase=3200}]
  fun demo () =
    let
      val result = summarize 2000 customers
      val names = List.map (fn {name,...}:customer => name) (#selected result)
    in
      print ("Total customers: " ^ Int.toString (#count result) ^ "\n");
      print ("Customers with missing emails: " ^ Int.toString (#missing result) ^ "\n");
      print ("Total purchases: " ^ Int32.toString (#total result) ^ "\n");
      print ("Customers meeting threshold: " ^ String.concatWith ", " names ^ "\n");
      print ("Filtered total purchases: " ^ Int32.toString (#filteredTotal result) ^ "\n");
      List.app (fn {id,name,email,purchase}:customer =>
        print (Int.toString id ^ " | " ^ name ^ " | " ^ emailText email ^ " | " ^ Int32.toString purchase ^ "\n")) customers;
      (ignore (summarize 2000 [{id=105,name="",email=NONE,purchase=0}])
       handle InvalidCustomer message => print ("Rejected invalid customer: " ^ message ^ "\n"))
    end
end
val _ = Customers.demo ();
