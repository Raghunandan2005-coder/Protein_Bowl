-- users
CREATE TABLE users(
         id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
		 full_name VARCHAR(150),
		 phone_number VARCHAR(20) UNIQUE NOT NULL,
		 is_phone_verified BOOLEAN NOT NULL DEFAULT FALSE,
		 is_active BOOLEAN NOT NULL DEFAULT TRUE,
		 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
		 updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

--roles 
CREATE TABLE roles(
     id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
	 name VARCHAR(50) UNIQUE NOT NULL,
	 description VARCHAR(255),
	 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()	 
);

--User roles 

CREATE  TABLE user_roles(
     user_id UUID NOT NULL,
	 role_id UUID NOT NULL,

	 assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
	 assigned_by UUID,

	 CONSTRAINT pk_user_roles
	      PRIMARY KEY(user_id,role_id),
		  
	 CONSTRAINT fk_user_roles_user
	      FOREIGN KEY (user_id) REFERENCES users(id),
     CONSTRAINT fk_user_roles_role
	      FOREIGN KEY (role_id) REFERENCES roles(id),
		  
     CONSTRAINT fk_user_roles_assigned_by
	        FOREIGN KEY (assigned_by)
			REFERENCES users(id)
	    
);



-- customer_profiles

CREATE TABLE customer_profiles(
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
	user_id UUID UNIQUE NOT NULL,
	date_of_birth DATE,
	gender VARCHAR(10),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
	updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

	CONSTRAINT fk_customer_profiles_user
	     FOREIGN KEY (user_id)
		 REFERENCES users(id)
);

-- addresses

CREATE TABLE addresses(
     id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
	 user_id UUID NOT NULL,
	 address_line_1 VARCHAR(255) NOT NULL,
	 address_line_2 VARCHAR(255),
	 city VARCHAR(100) NOT NULL,
	 state VARCHAR(100) NOT NULL,
	 postal_code VARCHAR(10) NOT NULL,
	 country VARCHAR (100) NOT NULL,
	 landmark VARCHAR(255),
	 is_default BOOLEAN NOT NULL DEFAULT FALSE,
	 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

	 CONSTRAINT fk_addresses_user
	      FOREIGN KEY (user_id)
		  REFERENCES users(id)
);


--OTP verification 

CREATE TABLE otp_verifications(
     id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

	 phone_number VARCHAR(20) NOT NULL,
	 otp_hash VARCHAR (255) NOT NULL,
	 purpose VARCHAR(30) NOT NULL,
	 expires_at TIMESTAMPTZ NOT NULL,
	 verfied_at TIMESTAMPTZ,
	 attempts INTEGER NOT NULL DEFAULT 0,
	 created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


---gyms 

CREATE TABLE gyms(
     id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
	 name VARCHAR(150) NOT NULL,
	 phone_number VARCHAR(20),
	 email VARCHAR(150),

	 address_line_1 VARCHAR (255) NOT NULL,
	 address_line_2 VARCHAR (255),

	 city VARCHAR(100) NOT NULL,
	 state VARCHAR (100) NOT NULL,
	 postal_code VARCHAR(10) NOT NULL,
	 country VARCHAR(100) NOT NULL DEFAULT 'India',

	 status VARCHAR(30) NOT NULL DEFAULT 'pending'
	      CHECK(status IN ('pending','active','inactive','rejected')),


     created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
	 updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
)


-- gym users 

CREATE TABLE gym_users(
       id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

	   gym_id UUID NOT NULL,
	   user_id UUID NOT NULL,

	   role VARCHAR(30) NOT NULL 
	        CHECK (role IN ('owner','trainer','staff')),

	   joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

	   is_active BOOLEAN NOT NULL DEFAULT TRUE,

	   CONSTRAINT fk_gym_users_gym
	       FOREIGN KEY (gym_id) REFERENCES gyms(id),

	   CONSTRAINT fk_gym_user_user
	       FOREIGN KEY (user_id) REFERENCES users(id),
	   CONSTRAINT uq_gym_users_membership
	        UNIQUE(gym_id,user_id)

	   
);

-- trainer profiles 

CREATE TABLE trainer_profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id UUID UNIQUE NOT NULL,

    qualification VARCHAR(150),

    experience_years INTEGER
        CHECK (experience_years >= 0),

    specialization VARCHAR(150),

    certification_details TEXT,

    bio TEXT,

    is_verified BOOLEAN NOT NULL DEFAULT FALSE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_trainer_profiles_user
        FOREIGN KEY (user_id) REFERENCES users(id)
);

-- trainer_customer_relationships 


CREATE TABLE trainer_customer_relationships (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    trainer_id UUID NOT NULL,
    customer_id UUID NOT NULL,

	started_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
	end_at TIMESTAMPTZ,

	is_active BOOLEAN NOT NULL DEFAULT TRUE,
	created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

	CONSTRAINT fk_trainer_customer_trainer
	      FOREIGN KEY (trainer_id) REFERENCES users(id),
    CONSTRAINT uq_trainer_customer
	      UNIQUE (trainer_id,customer_id),
	constraint chk_trainer_Customer_not_same
	      CHECK (trainer_id<>customer_id)
);



-- Fitnees & Nutrition Assessment 


CREATE TABLE fitness_assessments (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
	  customer_id UUID NOT NULL,
	  fitness_goal VARCHAR(50) NOT NULL
	  CHECK (
           fitness_goal IN (
             'weight_loss',
			 'fat_loss',
			 'muscle_building',
			 'maintenance'
		   )
	   ),
	   
	  activity_level VARCHAR(50) NOT NULL 
	  CHECK (
         activity_level IN (
             'sedentary',
			 'lightly_active',
			 'moderately_active',
			 'very_active'
		 )

      ),
	  workout_days_per_week INTEGER 
	      CHECK (workout_days_per_week BETWEEN 0 and 7),
	  assessment_date DATE NOT NULL DEFAULT CURRENT_DATE,
	  notes TEXT,
	  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

	  CONSTRAINT fk_fitness_assesmens_customer
	        FOREIGN KEY (customer_id) REFERENCES users(id)
);



-- customer Metrics 

CREATE TABLE customer_metrics(
       id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

	   customer_id UUID NOT  NULL,

	   height_cm NUMERIC(5,2),
	   weight_kg NUMERIC(5,2),


	   body_fat_percentage NUMERIC (5,2),
	   recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
	   notes TEXT,
	   created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

	   CONSTRAINT fk_customer_metrics_customer
	       FOREIGN KEY (customer_id) REFERENCES users(id),

	   CONSTRAINT chk_customer_metrics_height
	       CHECK (height_cm IS NULL OR height_cm >0),

	   CONSTRAINT chk_customer_metrics_weight 
	        CHECK (weight_kg IS NULL OR weight_kg>0),
	   CONSTRAINT chk_customers_metrics_body_fat
	         CHECK (
                 body_fat_percentage IS NULL
				 OR body_fat_percentage BETWEEN 0 and 100
				 ),
		CONSTRAINT chk_customers_metrics_has_measurement
		       CHECK (
                  height_CM IS NOT NULL 
				  OR weight_kg IS NOT NULL
				  OR body_fat_percentage IS NOT NULL
				  
			   )

);

-- diteray prefernces 

CREATE TABLE dietary_Preferencs(
   id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
   customer_id UUID NOT NULL UNIQUE,
   diet_type VARCHAR(50) NOT NULL
        CHECK (
            diet_type IN (
              'vegetarian',
			  'non_vegetraian',
			  'vegan',
			  'eggetarian',
			  'pescatarian'
			  
			)
		),

	   food_allergies TEXT,
	   food_dislikes TEXT,
	   dietary_restrictions TEXT,
	   additional_preferences TEXT,

	   created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
	   updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),


	   CONSTRAINT fk_dietry_preferences_customer
	          FOREIGN KEY (customer_id) REFERENCES users(id)
);




