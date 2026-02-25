-- =============================================
-- USER PROVIDED DDL
-- =============================================

CREATE TABLE IF NOT EXISTS public.login_master
(
    login_id bigserial,
    district_code character varying(2) COLLATE pg_catalog."default" NOT NULL DEFAULT 0,
    taluk_code character varying(2) COLLATE pg_catalog."default",
    role_id integer NOT NULL,
    user_name character varying(20) COLLATE pg_catalog."default" NOT NULL,
    display_name character varying(50) COLLATE pg_catalog."default" NOT NULL,
    password character varying(64) COLLATE pg_catalog."default" NOT NULL,
    address character varying(250) COLLATE pg_catalog."default",
    email character varying(35) COLLATE pg_catalog."default",
    phone character varying(30) COLLATE pg_catalog."default",
    login_date date,
    login_time time without time zone,
    attempt_count integer NOT NULL DEFAULT 0,
    is_active bit(1) NOT NULL DEFAULT '1'::"bit",
    ref_code character varying(64) COLLATE pg_catalog."default",
    reset_password boolean DEFAULT false,
    last_password_change_date date,
    block_code character varying(5) COLLATE pg_catalog."default",
    panchayat_code character varying(5) COLLATE pg_catalog."default",
    updated_on timestamp without time zone DEFAULT now(),
    rdo_code character varying(2) COLLATE pg_catalog."default",
    bank_branch_id bigint DEFAULT '-1'::integer,
    bank_id bigint DEFAULT '-1'::integer,
    bank_agent_id bigint DEFAULT '-1'::integer,
    department_id integer DEFAULT '-1'::integer,
    company_id integer DEFAULT '-1'::integer,
    CONSTRAINT login_master_pkey PRIMARY KEY (login_id),
    CONSTRAINT login_master_user_name_key UNIQUE (user_name)
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.login_master OWNER to postgres;
COMMENT ON TABLE public.login_master IS 'User credential';

CREATE TABLE IF NOT EXISTS public.login_details
(
    login_details_id bigserial,
    user_name character varying(30) COLLATE pg_catalog."default" NOT NULL,
    session_id character varying(32) COLLATE pg_catalog."default" NOT NULL,
    ip_address character varying(16) COLLATE pg_catalog."default" NOT NULL,
    login_date date,
    login_time time without time zone,
    logout_date date,
    logout_time time without time zone,
    visited_pages text COLLATE pg_catalog."default",
    CONSTRAINT logindetails_pkey PRIMARY KEY (login_details_id)
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.login_details OWNER to postgres;
COMMENT ON TABLE public.login_details IS 'Records the Login details';

CREATE INDEX IF NOT EXISTS idx_login_details
    ON public.login_details USING btree
    (user_name COLLATE pg_catalog."default" ASC NULLS LAST, login_date ASC NULLS LAST)
    TABLESPACE pg_default;    
    
CREATE TABLE IF NOT EXISTS public.login_failed
(
    login_failed_id bigserial,
    user_name character varying(30) COLLATE pg_catalog."default",
    session_id character varying(32) COLLATE pg_catalog."default" NOT NULL,
    ip_address character varying(16) COLLATE pg_catalog."default" NOT NULL,
    login_date date,
    login_time time without time zone,
    CONSTRAINT loginfailed_pkey PRIMARY KEY (login_failed_id)
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.login_failed OWNER to postgres;
COMMENT ON TABLE public.login_failed IS 'Records the failed login attempts';   

CREATE TABLE IF NOT EXISTS public.login_pwd_hist
(
    login_id bigint NOT NULL,
    user_name character varying(30) COLLATE pg_catalog."default",
    password character varying(64) COLLATE pg_catalog."default" NOT NULL,
    updated_by character varying(30) COLLATE pg_catalog."default",
    updated_on timestamp without time zone NOT NULL DEFAULT now()
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.login_pwd_hist OWNER to postgres;
COMMENT ON TABLE public.login_pwd_hist IS 'Last used password';

CREATE INDEX IF NOT EXISTS idx_login_pwd_hist
    ON public.login_pwd_hist USING btree
    (user_name COLLATE pg_catalog."default" ASC NULLS LAST)
    TABLESPACE pg_default;
    
CREATE TABLE IF NOT EXISTS public.login_concurrent_session
(
    login_id bigint NOT NULL,
    session_id character varying(32) COLLATE pg_catalog."default",
    login_date timestamp without time zone DEFAULT now(),
    logout_date timestamp without time zone,
    CONSTRAINT login_concurrent_session_pkey PRIMARY KEY (login_id)
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.login_concurrent_session OWNER to postgres;
COMMENT ON TABLE public.login_concurrent_session IS 'To check the concurrent session usage';
   
-- Sequence for log_event
CREATE SEQUENCE IF NOT EXISTS public.log_event_event_id_seq
    INCREMENT 1
    START 1
    MINVALUE 1
    MAXVALUE 9223372036854775807
    CACHE 1;

ALTER SEQUENCE public.log_event_event_id_seq
    OWNER TO postgres;

CREATE TABLE IF NOT EXISTS public.log_event
(
    event_id bigint NOT NULL DEFAULT nextval('log_event_event_id_seq'::regclass),
    login_details_id bigint,
    user_name character varying(30) COLLATE pg_catalog."default" NOT NULL,
    event_date timestamp with time zone DEFAULT now(),
    page_name character varying(255) COLLATE pg_catalog."default",
    transaction_type smallint,
    primary_data character varying(255) COLLATE pg_catalog."default",
    ip_address character varying(16) COLLATE pg_catalog."default",
    CONSTRAINT log_event_key PRIMARY KEY (event_id)
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.log_event OWNER to postgres;
COMMENT ON TABLE public.log_event IS 'Records the Major Transactions';

-- Sequence for log_error
CREATE SEQUENCE IF NOT EXISTS public.log_error_error_id_seq
    INCREMENT 1
    START 1
    MINVALUE 1
    MAXVALUE 9223372036854775807
    CACHE 1;

ALTER SEQUENCE public.log_error_error_id_seq
    OWNER TO postgres;

CREATE TABLE IF NOT EXISTS public.log_error
(
    error_id bigint NOT NULL DEFAULT nextval('log_error_error_id_seq'::regclass),
    login_details_id bigint,
    user_name character varying(30) COLLATE pg_catalog."default" NOT NULL,
    err_occured_date timestamp with time zone DEFAULT now(),
    page_name character varying(250) COLLATE pg_catalog."default",
    err_no smallint,
    err_description character varying COLLATE pg_catalog."default",
    err_line_no character varying(5) COLLATE pg_catalog."default",
    ip_address character varying(16) COLLATE pg_catalog."default",
    CONSTRAINT log_error_key PRIMARY KEY (error_id)
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.log_error OWNER to postgres;
COMMENT ON TABLE public.log_error IS 'Records the error';    

CREATE TABLE IF NOT EXISTS public.mst_role
(
    role_id integer NOT NULL,
    role_name character varying(30) COLLATE pg_catalog."default" NOT NULL,
    role_desc character varying(250) COLLATE pg_catalog."default",
    role_level integer,
    role_short_desc character varying(10) COLLATE pg_catalog."default",
    order_id character varying COLLATE pg_catalog."default" DEFAULT 2,
    reporting_role_id integer,
    updated_on timestamp without time zone DEFAULT now(),
    updated_by character varying(30) COLLATE pg_catalog."default",
    CONSTRAINT mst_role_pkey PRIMARY KEY (role_id)
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.mst_role OWNER to postgres;
COMMENT ON TABLE public.mst_role IS 'Define the user role';

CREATE TABLE IF NOT EXISTS public.mst_permission
(
    permission_id integer NOT NULL,
    permission_desc character varying(250) COLLATE pg_catalog."default" NOT NULL,
    CONSTRAINT mst_permission_pkey PRIMARY KEY (permission_id)
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.mst_permission OWNER to postgres;
COMMENT ON TABLE public.mst_permission IS 'Permission to the Role like READ, WRITE, DELETE and VIEW';

CREATE TABLE IF NOT EXISTS public.link_role_permission
(
    role_id character varying(10) COLLATE pg_catalog."default" NOT NULL,
    permission_id integer NOT NULL,
    access_page_id integer NOT NULL,
    CONSTRAINT link_role_permission_pkey PRIMARY KEY (role_id, permission_id, access_page_id)
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.link_role_permission OWNER to postgres;
COMMENT ON TABLE public.link_role_permission IS 'Assign a access page and permission to the role';		
		
CREATE TABLE IF NOT EXISTS public.mst_menu
(
    menuid integer NOT NULL,
    parentid integer,
    menuname character varying(50) COLLATE pg_catalog."default" NOT NULL DEFAULT '0'::character varying,
    menulink character varying(250) COLLATE pg_catalog."default",
    notes character varying(250) COLLATE pg_catalog."default",
    priority integer NOT NULL DEFAULT 100,
    ishide integer NOT NULL DEFAULT 0,
    hasnewwindow boolean DEFAULT false,
    menu_name_tamil character varying(255) COLLATE pg_catalog."default",
    menu_help text COLLATE pg_catalog."default",
    updated_on timestamp without time zone DEFAULT now(),
    updated_by character varying(30) COLLATE pg_catalog."default",
    CONSTRAINT menumaster_pkey PRIMARY KEY (menuid)
)
TABLESPACE pg_default;

ALTER TABLE IF EXISTS public.mst_menu OWNER to postgres;
COMMENT ON TABLE public.mst_menu IS 'Menu master which used to create dynamic menu bar';

-- =============================================
-- LOGIC FUNCTION
-- =============================================

-- Enable pgcrypto for hashing
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Login Verification Function
CREATE OR REPLACE FUNCTION fn_login_verify(
    p_user_name TEXT,
    p_client_hash TEXT,
    p_salt TEXT,
    p_itno INTEGER,
    p_session_id TEXT,
    p_ip_address TEXT
) RETURNS TEXT AS $$
DECLARE
    v_login_id BIGINT;
    v_password_hash TEXT;
    v_is_active BIT(1);
    v_attempt_count INTEGER;
    v_rehash TEXT;
    v_combined TEXT;
    i INTEGER;
    v_login_details_id BIGINT;
BEGIN
    -- 1. Get User Details
    SELECT login_id, password, is_active, attempt_count
    INTO v_login_id, v_password_hash, v_is_active, v_attempt_count
    FROM public.login_master
    WHERE user_name = p_user_name;

    -- 2. Check if user exists
    IF v_login_id IS NULL THEN
        RETURN 'User name not found...'; -- Code 2
    END IF;

    -- 3. Check Account Status
    IF v_is_active = '0'::bit(1) THEN
        RETURN 'Your account has de-activated.'; -- Code 4
    END IF;

    -- 4. Check Lockout (Example: >= 5 attempts)
    IF v_attempt_count >= 5 THEN
        RETURN 'User name is locked due to 5 failed login attempt. Try later...'; -- Code 5
    END IF;

    -- 5. Helper Logic for Re-hashing
    -- Java Logic: 
    -- strPwdHash = storedHash;
    -- for (z=0...strit) { strMerged = strSalt + strPwdHash; strPwdHash = sha256(strMerged); }
    
    v_rehash := v_password_hash;
    
    FOR i IN 1..p_itno LOOP
        v_combined := p_salt || v_rehash;
        -- digest returns bytea, encode converts to hex string
        v_rehash := encode(digest(v_combined, 'sha256'), 'hex');
    END LOOP;

    -- 6. Compare
    IF v_rehash = p_client_hash THEN
        -- SUCCESS
        
        -- Reset attempt count
        UPDATE public.login_master 
        SET attempt_count = 0, login_date = CURRENT_DATE, login_time = CURRENT_TIME
        WHERE login_id = v_login_id;
        
        -- Log Login Details
        INSERT INTO public.login_details (user_name, session_id, ip_address, login_date, login_time)
        VALUES (p_user_name, p_session_id, p_ip_address, CURRENT_DATE, CURRENT_TIME)
        RETURNING login_details_id INTO v_login_details_id;
        
        RETURN 'Success';
    ELSE
        -- FAILURE
        
        -- Increment attempt count
        UPDATE public.login_master 
        SET attempt_count = attempt_count + 1 
        WHERE login_id = v_login_id;
        
        -- Log Failed Attempt
        INSERT INTO public.login_failed (user_name, session_id, ip_address, login_date, login_time)
        VALUES (p_user_name, p_session_id, p_ip_address, CURRENT_DATE, CURRENT_TIME);
        
        RETURN 'User name and password does not match...'; -- Code 0
    END IF;

EXCEPTION WHEN OTHERS THEN
    RETURN 'DB Error: ' || SQLERRM;
END;
$$ LANGUAGE plpgsql;
