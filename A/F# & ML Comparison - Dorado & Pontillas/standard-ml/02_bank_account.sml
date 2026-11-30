signature BANK =
sig
  type account
  datatype kind = Savings | Current
  exception InvalidInitialBalance
  val create : kind -> Int32.int -> account
  val deposit : account -> Int32.int -> bool
  val withdraw : account -> Int32.int -> bool
  val balance : account -> Int32.int
end

structure Bank :> BANK =
struct
  datatype kind = Savings | Current
  exception InvalidInitialBalance
  type account = {deposit : Int32.int -> bool,
                  withdraw : Int32.int -> bool,
                  balance : unit -> Int32.int}
  fun create kind (initial : Int32.int) : account =
    if initial < 0 then raise InvalidInitialBalance
    else
      let
        (* Each account keeps its own balance. *)
        val funds = ref initial
        val fee : Int32.int = case kind of Savings => 0 | Current => 10
        val maximum = valOf Int32.maxInt
        (* Check for overflow before updating the balance. *)
        fun deposit amount =
          if amount > 0 andalso amount <= maximum - !funds
          then (funds := !funds + amount; true) else false
        fun withdraw amount =
          if amount > 0 andalso amount <= !funds andalso fee <= !funds - amount
          then (funds := !funds - amount - fee; true) else false
      in {deposit=deposit, withdraw=withdraw, balance=fn () => !funds} end
  fun deposit (account : account) amount = (#deposit account) amount
  fun withdraw (account : account) amount = (#withdraw account) amount
  fun balance (account : account) = (#balance account) ()
end

val _ =
  let
    val account = Bank.create Bank.Savings 1000
    fun show label = print (label ^ Int32.toString (Bank.balance account) ^ "\n")
  in
    show "Initial balance: ";
    Bank.deposit account 500; show "After deposit 500: ";
    Bank.withdraw account 300; show "After withdraw 300: ";
    Bank.deposit account (~200); show "After rejected deposit -200: ";
    Bank.withdraw account 5000; show "After rejected withdraw 5000: ";
    List.app (fn kind =>
      let val other = Bank.create kind 1000
          val _ = Bank.withdraw other 300
      in print ("Shared account abstraction balance: " ^ Int32.toString (Bank.balance other) ^ "\n") end)
      [Bank.Savings, Bank.Current]
  end;
