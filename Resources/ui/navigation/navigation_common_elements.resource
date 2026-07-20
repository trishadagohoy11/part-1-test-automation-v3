*** Variables ***
# Menu
${COMMON ELEMENTS - OPEN MENU BUTTON}          //button[@id='react-burger-menu-btn']
${COMMON ELEMENTS - ALL ITEMS BUTTON}          //a[@data-test='inventory-sidebar-link']
${COMMON ELEMENTS - ABOUT BUTTON}              //a[@data-test='about-sidebar-link']
${COMMON ELEMENTS - LOGOUT BUTTON}             //a[@data-test='logout-sidebar-link']
${COMMON ELEMENTS - RESET APP STATE BUTTON}    //a[@data-test='reset-sidebar-link']
${COMMON ELEMENTS - CLOSE MENU BUTTON}         //button[@id='react-burger-cross-btn']

# Cart
${COMMON ELEMENTS - CART BUTTON}               //a[@data-test='shopping-cart-link']
${COMMON ELEMENTS - CART BADGE}                //span[@data-test='shopping-cart-badge']
${COMMON ELEMENTS - ITEM NAME}                 //div[@data-test='inventory-item-name']
${COMMON ELEMENTS - ITEM CONTAINER}            //div[@data-test='inventory-item'][.//div[@data-test='inventory-item-name'][contains(.,'{item name}')]]