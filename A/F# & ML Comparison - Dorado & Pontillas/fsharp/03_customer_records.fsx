module Customers =
    type Customer = { Id: int; Name: string; Email: string option; Purchase: int }
    type Summary = { Count: int; Missing: int; Total: int; Selected: Customer list; FilteredTotal: int }
    exception InvalidCustomer of string
    let validate customer =
        if customer.Id <= 0 then raise (InvalidCustomer "ID must be positive")
        if System.String.IsNullOrWhiteSpace customer.Name then raise (InvalidCustomer "Name must not be blank")
        if customer.Purchase < 0 then raise (InvalidCustomer "Purchase must not be negative")
        match customer.Email with
        | None -> ()
        | Some address ->
            if System.String.IsNullOrWhiteSpace address then raise (InvalidCustomer "Present email must not be blank")
    let emailText email =
        match email with
        | None -> "Missing"
        | Some address -> address
    // Raise an exception if the purchase total overflows.
    let total rows = rows |> List.fold (fun sum customer -> Checked.(+) sum customer.Purchase) 0
    let summarize threshold rows =
        rows |> List.iter validate
        let selected = rows |> List.filter (fun customer -> customer.Purchase >= threshold)
        let missingCount =
            rows |> List.sumBy (fun customer ->
                match customer.Email with
                | None -> 1
                | Some _ -> 0)
        { Count=List.length rows; Missing=missingCount; Total=total rows
          Selected=selected; FilteredTotal=total selected }
    let customers =
        [{Id=101;Name="Alice";Email=Some "alice@example.com";Purchase=1500}
         {Id=102;Name="Ben";Email=None;Purchase=2500}
         {Id=103;Name="Carla";Email=Some "carla@example.com";Purchase=800}
         {Id=104;Name="David";Email=None;Purchase=3200}]
    let demo () =
        let result = summarize 2000 customers
        let names = result.Selected |> List.map (fun customer -> customer.Name) |> String.concat ", "
        printfn "Total customers: %d" result.Count
        printfn "Customers with missing emails: %d" result.Missing
        printfn "Total purchases: %d" result.Total
        printfn "Customers meeting threshold: %s" names
        printfn "Filtered total purchases: %d" result.FilteredTotal
        customers |> List.iter (fun c -> printfn "%d | %s | %s | %d" c.Id c.Name (emailText c.Email) c.Purchase)
        try summarize 2000 [{Id=105;Name="";Email=None;Purchase=0}] |> ignore
        with InvalidCustomer message -> printfn "Rejected invalid customer: %s" message
Customers.demo ()
