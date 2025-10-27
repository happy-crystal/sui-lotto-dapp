module lottery::lotto {
    use sui::coin;
    use sui::balance;
    use sui::transfer;
    use sui::tx_context;
    use sui::object;
    use std::vector;
    use std::option;
    use lottery::ticket;
    use lottery::vrf;
    use lottery::admin;

    struct Lotto has key {
        id: UID,
        tickets: vector<ticket::Ticket>,
        pool_balance: balance::Balance<SUI>,
        rollover_balance: balance::Balance<SUI>,
        walrus_uri: option::Option<vector<u8>>,
        house: admin::HouseCut,
        last_draw: u64,
    }

    public fun init(treasury: address, ctx: &mut TxContext): Lotto {
        Lotto {
            id: object::new(ctx),
            tickets: vector::empty<ticket::Ticket>(),
            pool_balance: balance::zero<SUI>(),
            rollover_balance: balance::zero<SUI>(),
            walrus_uri: option::none<vector<u8>>(),
            house: admin::new_house_cut(treasury),
            last_draw: 0,
        }
    }

    public fun set_walrus_uri(lotto: &mut Lotto, uri: vector<u8>) {
        lotto.walrus_uri = option::some<vector<u8>>(uri);
    }

    public fun buy_ticket(lotto: &mut Lotto, payment: coin::Coin<SUI>, ctx: &mut TxContext) {
        let value = coin::value(&payment);
        assert!(value >= 3_000_000_000 && value <= 10_000_000_000, 0);

        let ticket = ticket::create_ticket(tx_context::sender(ctx), value, ctx);
        vector::push_back(&mut lotto.tickets, ticket);
        balance::join(&mut lotto.pool_balance, coin::into_balance(payment));
    }

    public fun draw(lotto: &mut Lotto, ctx: &mut TxContext) {
        let rand = vrf::random_u64(ctx) % 100;
        if (rand < 55) {
            balance::join(&mut lotto.rollover_balance, balance::split(&mut lotto.pool_balance, balance::value(&lotto.pool_balance)));
            admin::take_rollover_cut(&lotto.house, &mut lotto.rollover_balance, balance::value(&lotto.rollover_balance));
            return;
        };

        let payout_percent = if (rand < 85) {
            if (rand < 30) { 30 } else if (rand < 60) { 50 } else { 70 }
        } else { 100 };

        let total_weight = vector::fold(&lotto.tickets, 0, |acc, t| acc + ticket::weight(&t));
        let winner_index = vrf::random_u64(ctx) % total_weight;

        let mut acc = 0;
        let mut winner_opt: option::Option<&ticket::Ticket> = option::none();
        for t in &lotto.tickets {
            acc = acc + ticket::weight(&t);
            if (winner_index < acc) {
                winner_opt = option::some(&t);
                break;
            }
        };

        let payout_amount = balance::value(&lotto.pool_balance) * payout_percent / 100;
        let payout_coin = balance::split(&mut lotto.pool_balance, payout_amount);
        let winner = option::extract(winner_opt);
        transfer::transfer(balance::into_coin(payout_coin), ticket::owner(winner));

        admin::take_sales_cut(&lotto.house, &mut lotto.pool_balance, balance::value(&lotto.pool_balance));
        lotto.tickets = vector::empty<ticket::Ticket>();
        lotto.last_draw = tx_context::epoch(ctx);
    }
}
