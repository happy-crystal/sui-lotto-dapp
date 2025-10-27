module lottery::vrf {
    use sui::tx_context;

    public fun random_u64(ctx: &mut TxContext): u64 {
        tx_context::random(ctx)
    }
}
