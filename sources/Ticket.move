module lottery::ticket {
    use sui::object;
    use sui::tx_context;

    struct Ticket has key, store {
        id: UID,
        player: address,
        amount: u64,
        weight: u64,
    }

    public fun create_ticket(player: address, amount: u64, ctx: &mut TxContext): Ticket {
        let weight = amount;
        Ticket { id: object::new(ctx), player, amount, weight }
    }

    public fun owner(ticket: &Ticket): address { ticket.player }
    public fun weight(ticket: &Ticket): u64 { ticket.weight }
    public fun amount(ticket: &Ticket): u64 { ticket.amount }
}
