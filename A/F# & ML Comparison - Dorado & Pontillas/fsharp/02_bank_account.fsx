module Bank =
    exception InvalidInitialBalance
    type IAccount =
        abstract Deposit: int -> bool
        abstract Withdraw: int -> bool
        abstract Balance: int

    [<AbstractClass>]
    type Account(initial: int) =
        do if initial < 0 then raise InvalidInitialBalance
        let mutable balance = initial
        abstract WithdrawalFee: int
        interface IAccount with
            member _.Balance = balance
            member _.Deposit amount =
                // Check for overflow before updating the balance.
                if amount > 0 && amount <= System.Int32.MaxValue - balance then
                    balance <- balance + amount
                    true
                else false
            member this.Withdraw amount =
                let fee = this.WithdrawalFee
                if amount > 0 && amount <= balance && fee >= 0 && fee <= balance - amount then
                    balance <- balance - amount - fee
                    true
                else false

    type SavingsAccount(initial) =
        inherit Account(initial)
        override _.WithdrawalFee = 0
    type CurrentAccount(initial) =
        inherit Account(initial)
        override _.WithdrawalFee = 10

    let demo () =
        let account = SavingsAccount(1000) :> IAccount
        let show label = printfn "%s%d" label account.Balance
        show "Initial balance: "
        account.Deposit 500 |> ignore
        show "After deposit 500: "
        account.Withdraw 300 |> ignore
        show "After withdraw 300: "
        account.Deposit -200 |> ignore
        show "After rejected deposit -200: "
        account.Withdraw 5000 |> ignore
        show "After rejected withdraw 5000: "
        let accounts: IAccount list = [SavingsAccount(1000); CurrentAccount(1000)]
        accounts |> List.iter (fun other ->
            other.Withdraw 300 |> ignore
            printfn "Shared account abstraction balance: %d" other.Balance)
Bank.demo ()
