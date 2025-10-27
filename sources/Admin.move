module lottery::admin {
    use sui::balance;
    use sui::coin;
    use sui::transfer;

    struct HouseCut has store {
        treasury: address,
        sales_cut_bps: u64,
        rollover_cut_bps: u64,
    }

    public fun new_house_cut(treasury: address): HouseCut {
        HouseCut { treasury, sales_cut_bps: 3000, rollover_cut_bps: 500 }
    }

    public fun take_sales_cut(house: &HouseCut, pool: &mut balance::Balance<SUI>, amount: u64) {
        let cut_amount = (amount * house.sales_cut_bps) / 10000;
        let cut_coin = balance::split(pool, cut_amount);
        transfer::transfer(balance::into_coin(cut_coin), house.treasury);
    }

    public fun take_rollover_cut(house: &HouseCut, rollover: &mut balance::Balance<SUI>, amount: u64) {
        let cut_amount = (amount * house.rollover_cut_bps) / 10000;
        let cut_coin = balance::split(rollover, cut_amount);
        transfer::transfer(balance::into_coin(cut_coin), house.treasury);
    }
}
