describe("Prairie Tech Store Checkout", () => {
  beforeEach(() => {
    cy.clearCookies();
  });

  function addProductAndOpenCheckout() {
    cy.visit("/");
    cy.get('a[href^="/products/"]').first().click();
    cy.contains("button, input[type='submit']", "Add to Cart").click();
    cy.visit("/checkout");
  }

  it("completes a successful checkout", () => {
    addProductAndOpenCheckout();

    cy.get('input[name="customer_name"]').type("Test Customer");
    cy.get('input[name="email"]').type("test@example.com");
    cy.get('textarea[name="address"]').type("123 Test Street");
    cy.get('input[name="city"]').type("Winnipeg");
    cy.get('select[name="province_id"]').select("Manitoba");
    cy.get('input[name="postal_code"]').type("R2C 1A1");

    cy.contains("input[type='submit']", "Place Order").click();

    cy.contains("Your order was placed successfully!").should("be.visible");
    cy.url().should("include", "/orders/");
  });

  it("blocks checkout when required customer name is missing", () => {
    addProductAndOpenCheckout();

    cy.get('input[name="customer_name"]').clear();
    cy.get('input[name="email"]').type("test@example.com");
    cy.get('textarea[name="address"]').type("123 Test Street");
    cy.get('input[name="city"]').type("Winnipeg");
    cy.get('select[name="province_id"]').select("Manitoba");
    cy.get('input[name="postal_code"]').type("R2C 1A1");

    cy.contains("input[type='submit']", "Place Order").click();

    cy.get('input[name="customer_name"]')
      .should("have.prop", "validity.valid", false);

    cy.url().should("include", "/checkout");
  });
});
