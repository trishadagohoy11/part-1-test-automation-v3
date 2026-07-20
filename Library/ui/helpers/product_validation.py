from robot.api.deco import keyword

# products.yaml is the source of truth for what Swag Labs' inventory page
# should be showing. Unlike accounts.yaml (checked against a hardcoded
# reference), there's no independent doc to check products.yaml against -
# so this validates the other direction: what's actually rendered on the
# page, against the file.


@keyword('Validate Product Details')
def validate_product_details(item_name, description, price, button, products_data):
    """Asserts that a scraped inventory item's description, price, and
    add-to-cart button data-test match the documented product in
    products.yaml, failing with a specific message if not."""
    products = products_data["products"]
    matches = [product for product in products if product["name"] == item_name]
    assert matches, (
        f"'{item_name}' is not a documented product in products.yaml "
        f"(documented products: {sorted(product['name'] for product in products)})"
    )
    expected = matches[0]

    assert description == expected["description"], (
        f"'{item_name}' description on the page ('{description}') doesn't "
        f"match products.yaml ('{expected['description']}')"
    )
    assert price == expected["price"], (
        f"'{item_name}' price on the page ('{price}') doesn't match "
        f"products.yaml ('{expected['price']}')"
    )
    assert button == expected["button"], (
        f"'{item_name}' add-to-cart data-test on the page ('{button}') "
        f"doesn't match products.yaml ('{expected['button']}')"
    )