CREATE TABLE categories(
       id  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
       name VARCHAR(100) NOT NULL UNIQUE,
	   description TEXT,
	   image_url TEXT, 
	   is_active BOOLEAN NOT NULL DEFAULT TRUE,
	   display_order INTEGER NOT NULL DEFAULT 0,
	   created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
       updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
	        
);


CREATE TABLE products(
       id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
	   category_id UUID NOT NULL,
	   NAME VARCHAR (150) NOT NULL,
	   description TEXT,

	   price NUMERIC (10,2) NOT NULL 
	         CHECK (price >=0),
	   is_available BOOLEAN NOT NULL DEFAULT TRUE,
	   preparation_time_minutes INTEGER,

	   created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
	   updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),


	   CONSTRAINT fk_products_category
	          FOREIGN KEY (category_id) REFERENCES categories(id),
       CONSTRAINT chk_products_prepration_time
	           CHECK(
                preparation_time_minutes IS NULL
				OR preparation_time_minutes >=0
				
			   )
			 
);




CREATE TABLE ingredients(
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
	name VARCHAR(150) NOT NULL UNIQUE,
	description TEXT,
	unit VARCHAR(30) NOT NULL,
	is_active BOOLEAN NOT NULL DEFAULT TRUE,
	created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
	updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()

);

CREATE TABLE product_ingredients( 
        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

		product_id UUID NOT NULL,
		ingredient_id UUID NOT NULL,

		quantity NUMERIC (10,2) NOT NULL 
		      CHECK (quantity >0),
	     created_at TIMESTAMPTZ  NOT NULL DEFAULT NOW(),

		 CONSTRAINT fk_product_ingerdients_product
		      FOREIGN KEY (product_id) REFERENCES products(id),

		 CONSTRAINT fk_product_ingredients_ingredient
		      FOREIGN KEY(ingredient_id) REFERENCES ingredients(id),

		 CONSTRAINT uq_product_ingredient
		      UNIQUE (product_id,ingredient_id)

);



CREATE TABLE nutrition_facts (
     id  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
	 product_id UUID NOT NULL UNIQUE,

	 calories NUMERIC(10,2) NOT NULL,
	 protien_g NUMERIC(10,2) NOT NULL,
	 carbohydrates_g NUMERIC (10,2) NOT NULL,
	 fat_g NUMERIC(10,2) NOT NULL,
	 fibre_g NUMERIC(10,2),
	 serving_size_g NUMERIC (10,2) NOT NULL,

	 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
	 updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

	 CONSTRAINT fk_nutrition_facts_product
	      FOREIGN kEY (product_id) REFERENCES products(id),
	 CONSTRAINT chk_nutrition_calories
	      CHECK (calories >=0),
	 CONSTRAINT chk_nutrition_protien
	      CHECK  (protien_g >=0),
     CONSTRAINT chk_nutrition_carbs
	       CHECK (carbohydrates_g >=0),
	 CONSTRAINT chk_nutrition_fat
	       CHECK (fat_g >=0),
	 CONSTRAINT chk_nutrition_fibre
	       CHECK (fibre_g is NULL or fibre_g >=0),
	 CONSTRAINT chk_nutrition_serving_size
	       CHECK (serving_size_g >0)
		  
);


CREATE TABLE product_images( 
       id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

	   product_id UUID NOT NULL,
       image_url TEXT NOT NULL,
	   is_primary BOOLEAN NOT NULL DEFAULT FALSE,
	   display_order INTEGER NOT NULL DEFAULT 0,
	   created_at TIMESTAMPTZ NOT NULL DEFAULT NOw(),
	   CONSTRAINT fk_product_images_product
	         FOREIGN KEY (product_id) REFERENCES products(id)
	   
  
);



CREATE TABLE food_plans ( 
     id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

	 customer_id UUID NOT NULL,
	 created_by UUID,

	 plan_name VARCHAR(50) NOT NULL,
	 plan_type VARCHAR(30) NOT NULL
	     CHECK (
             plan_type IN (
			     'ai_generated',
				 'trainer_created'
				  )
	      ),
	 start_date DATE,
	 end_date DATE,

	 status VARCHAR(30) NOT NULL DEFAULT 'draft'
	     CHECK (
           status IN (
              'draft',
			  'active',
			  'completed',
			  'cancelled'
		   )
		 ),
      notes TEXT,

	  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
	  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

	  CONSTRAINT fk_food_plans_customer
	        FOREIGN KEY (customer_id) REFERENCES users(id),
	  CONSTRAINT fk_food_plans_creator
	        FOREIGN KEY (created_by) REFERENCES users(id),
	  CONSTRAINT chk_food_plan_dates
	         CHECK(
               end_date IS NULL 
			   OR start_date IS NULL
			   OR end_date >= start_date 

			   
			 )
		 
 );




CREATE TABLE food_plan_items(
         id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
		 food_plan_id UUID NOT NULL,
		 product_id UUID NOT NULL,

		 meal_type VARCHAR(30) NOT NULL
		   CHECK (
              meal_type IN (
                 'breakfast',
				 'lunch',
				 'dinner',
				 'snack'
			  )
		   ),
		  quantity NUMERIC (8,2) NOT NULL DEFAULT 1 
		       CHECK (quantity >0),
		  day_number INTEGER 
		       CHECK (day_number IS NULL OR day_number >0),
		  notes TEXT,
		  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

		  CONSTRAINT fk_food_paln_items_plan
		         FOREIGN KEY(food_plan_id) REFERENCES food_plans(id),
		  CONSTRAINT fk_foof_Plan_items_product
		         FOREIGN KEY(product_id) REFERENCES products(id)
);


CREATE TABLE ai_recommendation_logs (
       id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
	   customer_id UUID NOT NULL,
	   food_plan_id UUID,

	   recommendation_type VARCHAR(50) NOT NULL 
	     CHECK (
            recommendation_type IN (
               'food_plan',
			   'product_recommendation',
			   'nutrition_suggestion'
			)
		 ),
		 input_summary TEXT,
		 recommendation_summary TEXT,

		 model_name VARCHAR (100),
		 status VARCHAR(30) NOT NULL DEFAULT 'success'
		 CHECK (
           status IN(
               'success',
			   'failed'
		   )
		   ),
		 error_message TEXT,
		 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

		 CONSTRAINT fk_ai_logs_customer
		       FOREIGN KEY (customer_id) REFERENCES users(id),
		 CONSTRAINT fk_ai_logs_food_plan
		       FOREIGN KEY (food_plan_id) REFERENCES food_plans(id)
);


CREATE TABLE carts (
   id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

   customer_id UUID NOT NULL UNIQUE,

   created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
   updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

   CONSTRAINT fk_carts_customer
        FOREIGN KEY (customer_id) REFERENCES users(id)

		
);


CREATE TABLE cart_items(
       id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

	   cart_id UUID NOT NULL,
	   product_id UUID NOT NULL,

	   quantity INTEGER NOT NULL DEFAULT 1
	        CHECK (quantity >0 ),
	   added_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
	   updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

	   CONSTRAINT fk_cart_items_cart
	       FOREIGN KEY (cart_id) REFERENCES carts(id),
	   CONSTRAINT fk_cart_items_product
	       FOREIGN KEY (product_id) REFERENCES products(id),
	   CONSTRAINT uq_cart_product
	        UNIQUE(cart_id,product_id)
);


CREATE TABLE orders(
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

	   customer_id UUID NOT NULL,
	   address_id  UUID,

	   order_number VARCHAR(50) UNIQUE NOT NULL,

	   fulfillment_type VARCHAR(30) NOT NULL
	        CHECK ( 
			    fulfillment_type IN (
                     'delivery',
					 'pickup'
				)
			),
	   status VARCHAR(30) NOT NULL DEFAULT 'pending'
	      CHECK (
             status IN (
                   'pending',
				   'confirmed'
				   'preparing'
				   'ready',
				   'completed',
				   'cancelled'
			 )
		  ),
		  total_amount NUMERIC (10,2) NOT NULL
		     CHECK (total_amount >=0),
		  customer_notes TEXT,
		  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
		  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

		  CONSTRAINT fk_orders_customer
		         FOREIGN KEY (customer_id) REFERENCES users(id),
		  CONSTRAINT fk_orders_address
		         FOREIGN KEY (address_id) REFERENCES addresses(id)
				 
);


 CREATE TABLE order_items(
     id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

	 order_id UUID NOT NULL,
	 product_id UUID NOT NULL,

	 quantity INTEGER NOT NULL 
	    CHECK (quantity >0),
	 unit_price NUMERIC (10,2) NOT NULL 
	     CHECK (unit_price>=0),

	 subtotal NUMERIC (10,2) NOT NULL
	      CHECK (subtotal>=0),

	 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

	 CONSTRAINT fk_order_items_product
	      FOREIGN KEY (product_id) REFERENCES products(id),

	 CONSTRAINT chk_order_items_subtotal
	      CHECK (subtotal=quantity * unit_price)
 );




CREATE TABLE order_status_history (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

	  order_id UUID NOT NULL,
	  status VARCHAR (30) NOT NULL 
	     CHECK ( 
		   status IN (
               'pending',
			   'confirmed',
			   'preparing',
			   'ready',
			   'completed',
			   'cancelled'
		   )
		),
		changed_by UUID,
		notes TEXT,

		created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

		CONSTRAINT fk_order_status_history_order
		  FOREIGN KEY (order_id) REFERENCES orders(id),

		CONSTRAINT fk_order_status_history_user
		  FOREIGN KEY (changed_by) REFERENCES users(id)
);

