*** Variables ***
# Checkout Step 1
${CHECKOUT INFO PAGE - FIRST NAME FIELD}           //input[@data-test='firstName']
${CHECKOUT INFO PAGE - LAST NAME FIELD}            //input[@data-test='lastName']
${CHECKOUT INFO PAGE - POSTAL CODE FIELD}          //input[@data-test='postalCode']
${CHECKOUT INFO PAGE - ERROR MESSAGE}              //div[@class='error-message-container error']
${CHECKOUT INFO PAGE - CANCEL BUTTON}              //button[@data-test='cancel']
${CHECKOUT INFO PAGE - CONTINUE BUTTON}            //input[@data-test='continue']

# Checkout Step 2
${CHECKOUT OVERVIEW PAGE - CART LIST}              //div[@data-test='cart-list']
${CHECKOUT OVERVIEW PAGE - CART ITEM}              //div[@data-test='inventory-item']
${CHECKOUT OVERVIEW PAGE - ITEM QUANTITY}          //div[@data-test='item-quantity']
${CHECKOUT OVERVIEW PAGE - ITEM DESCRIPTION}       //div[@data-test='inventory-item-desc']
${CHECKOUT OVERVIEW PAGE - ITEM PRICE}             //div[@data-test='inventory-item-price']
${CHECKOUT OVERVIEW PAGE - PAYMENT INFO LABEL}     //div[@data-test='payment-info-label']
${CHECKOUT OVERVIEW PAGE - PAYMENT INFO VALUE}     //div[@data-test='payment-info-value']
${CHECKOUT OVERVIEW PAGE - SHIPPING INFO LABEL}    //div[@data-test='shipping-info-label']
${CHECKOUT OVERVIEW PAGE - SHIPPING INFO VALUE}    //div[@data-test='shipping-info-value']
${CHECKOUT OVERVIEW PAGE - TOTAL INFO LABEL}       //div[@data-test='total-info-label']
${CHECKOUT OVERVIEW PAGE - SUBTOTAL LABEL}         //div[@data-test='subtotal-label']
${CHECKOUT OVERVIEW PAGE - TAX LABEL}              //div[@data-test='tax-label']
${CHECKOUT OVERVIEW PAGE - TOTAL LABEL}            //div[@data-test='total-label']
${CHECKOUT OVERVIEW PAGE - CANCEL BUTTON}          //button[@data-test='cancel']
${CHECKOUT OVERVIEW PAGE - FINISH BUTTON}          //button[@data-test='finish']
${CHECKOUT OVERVIEW PAGE - TITLE}                  //span[@data-test='title']
${CHECKOUT OVERVIEW PAGE - SHOPPING CART BADGE}    //span[@data-test='shopping-cart-badge']

# Checkout Step 3
${CHECKOUT COMPLETE PAGE - HEADER}                 //h2[@data-test='complete-header']
${CHECKOUT COMPLETE PAGE - GENERATE PDF BUTTON}    //button[@data-test='generate-pdf-order']