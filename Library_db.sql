--
-- PostgreSQL database dump
--

-- Dumped from database version 17.5
-- Dumped by pg_dump version 17.5

-- Started on 2025-11-22 08:49:21

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 224 (class 1259 OID 25365)
-- Name: book; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.book (
    book_id integer NOT NULL,
    title text NOT NULL,
    author text NOT NULL,
    category_id integer,
    publisher_id integer,
    total_copies integer DEFAULT 1 NOT NULL,
    available_copies integer DEFAULT 1 NOT NULL,
    added_by integer,
    added_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.book OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 25364)
-- Name: book_book_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.book_book_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.book_book_id_seq OWNER TO postgres;

--
-- TOC entry 4855 (class 0 OID 0)
-- Dependencies: 223
-- Name: book_book_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.book_book_id_seq OWNED BY public.book.book_id;


--
-- TOC entry 226 (class 1259 OID 25392)
-- Name: borrow; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.borrow (
    borrow_id integer NOT NULL,
    user_id integer,
    book_id integer,
    borrow_date date,
    due_date date,
    return_date date,
    returned boolean DEFAULT false,
    fine integer DEFAULT 0,
    return_requested boolean DEFAULT false
);


ALTER TABLE public.borrow OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 25391)
-- Name: borrow_borrow_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.borrow_borrow_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.borrow_borrow_id_seq OWNER TO postgres;

--
-- TOC entry 4856 (class 0 OID 0)
-- Dependencies: 225
-- Name: borrow_borrow_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.borrow_borrow_id_seq OWNED BY public.borrow.borrow_id;


--
-- TOC entry 220 (class 1259 OID 25343)
-- Name: category; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.category (
    category_id integer NOT NULL,
    category_name text NOT NULL
);


ALTER TABLE public.category OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 25342)
-- Name: category_category_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.category_category_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.category_category_id_seq OWNER TO postgres;

--
-- TOC entry 4857 (class 0 OID 0)
-- Dependencies: 219
-- Name: category_category_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.category_category_id_seq OWNED BY public.category.category_id;


--
-- TOC entry 222 (class 1259 OID 25354)
-- Name: publisher; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.publisher (
    publisher_id integer NOT NULL,
    publisher_name text NOT NULL
);


ALTER TABLE public.publisher OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 25353)
-- Name: publisher_publisher_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.publisher_publisher_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.publisher_publisher_id_seq OWNER TO postgres;

--
-- TOC entry 4858 (class 0 OID 0)
-- Dependencies: 221
-- Name: publisher_publisher_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.publisher_publisher_id_seq OWNED BY public.publisher.publisher_id;


--
-- TOC entry 218 (class 1259 OID 25330)
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    user_id integer NOT NULL,
    full_name text NOT NULL,
    email character varying(120) NOT NULL,
    password_hash text NOT NULL,
    role character varying(20) DEFAULT 'member'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.users OWNER TO postgres;

--
-- TOC entry 217 (class 1259 OID 25329)
-- Name: users_user_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.users_user_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_user_id_seq OWNER TO postgres;

--
-- TOC entry 4859 (class 0 OID 0)
-- Dependencies: 217
-- Name: users_user_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.users_user_id_seq OWNED BY public.users.user_id;


--
-- TOC entry 4666 (class 2604 OID 25368)
-- Name: book book_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.book ALTER COLUMN book_id SET DEFAULT nextval('public.book_book_id_seq'::regclass);


--
-- TOC entry 4670 (class 2604 OID 25395)
-- Name: borrow borrow_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.borrow ALTER COLUMN borrow_id SET DEFAULT nextval('public.borrow_borrow_id_seq'::regclass);


--
-- TOC entry 4664 (class 2604 OID 25346)
-- Name: category category_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.category ALTER COLUMN category_id SET DEFAULT nextval('public.category_category_id_seq'::regclass);


--
-- TOC entry 4665 (class 2604 OID 25357)
-- Name: publisher publisher_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.publisher ALTER COLUMN publisher_id SET DEFAULT nextval('public.publisher_publisher_id_seq'::regclass);


--
-- TOC entry 4661 (class 2604 OID 25333)
-- Name: users user_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users ALTER COLUMN user_id SET DEFAULT nextval('public.users_user_id_seq'::regclass);


--
-- TOC entry 4847 (class 0 OID 25365)
-- Dependencies: 224
-- Data for Name: book; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.book (book_id, title, author, category_id, publisher_id, total_copies, available_copies, added_by, added_at) FROM stdin;
18	Operating system	Ali Nawaz	13	7	11	11	1	2025-11-14 09:57:05.294443
19	Forty rules of love	Elif shafak	10	4	15	15	1	2025-11-14 10:01:19.975653
20	A Million Tears	JANE AUSTEN	10	5	19	19	1	2025-11-14 10:02:50.310391
9	Shikwa _jawab_e_shikwa	Allama Muhammad Iqbal	9	3	16	16	1	2025-10-30 09:59:37.670394
23	LABAIK	Mumtaz Mufti	12	5	2	2	1	2025-11-14 10:07:59.054844
26	Murder of History	K K Aziz	7	7	11	11	1	2025-11-14 10:20:38.730345
27	MUSHAF	Nimra Ahmad	10	3	11	11	1	2025-11-14 10:22:21.135366
28	Object oriented Programming	Waleed Ali	13	3	14	14	1	2025-11-14 10:24:31.341574
29	My Desent into death	Robert storm	8	7	14	14	1	2025-11-14 10:25:56.509947
24	"New Dream"	JANE AUSTEN	10	5	7	7	1	2025-11-14 10:16:18.847862
22	Computer Networks	Naz Riaz	13	6	18	18	1	2025-11-14 10:05:45.139284
25	"Ego is the Enemy"	Ryan holiday	4	7	12	12	1	2025-11-14 10:18:35.523587
21	C++	Naz Riaz	13	4	10	9	1	2025-11-14 10:04:27.09032
14	The Secret	Rhonda Bryne	4	4	18	18	1	2025-10-30 10:11:50.937945
16	PRIDE AND PREJUDICE	JANE AUSTEN	10	3	14	14	1	2025-11-14 09:44:01.188401
\.


--
-- TOC entry 4849 (class 0 OID 25392)
-- Dependencies: 226
-- Data for Name: borrow; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.borrow (borrow_id, user_id, book_id, borrow_date, due_date, return_date, returned, fine, return_requested) FROM stdin;
24	5	25	2025-11-18	2025-12-02	2025-11-18	t	0	f
25	2	21	2025-11-18	2025-12-02	\N	f	0	f
26	5	24	2025-11-19	2025-12-03	2025-11-19	t	0	f
27	5	22	2025-11-19	2025-12-03	2025-11-19	t	0	f
28	5	25	2025-11-19	2025-12-03	2025-11-19	t	0	f
29	5	21	2025-11-19	2025-12-03	2025-11-19	t	0	f
9	4	14	2025-10-30	2025-11-13	2025-11-09	t	0	f
\.


--
-- TOC entry 4843 (class 0 OID 25343)
-- Dependencies: 220
-- Data for Name: category; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.category (category_id, category_name) FROM stdin;
4	SELF DEVELOPMENT
7	History
8	Auto Biography
9	Poetry
10	Fiction
11	Music
12	Literature
13	Programming
\.


--
-- TOC entry 4845 (class 0 OID 25354)
-- Dependencies: 222
-- Data for Name: publisher; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.publisher (publisher_id, publisher_name) FROM stdin;
3	Hamlet
4	PEARL
5	PENGUIN BOOKS
6	Dogar
7	Pearson
\.


--
-- TOC entry 4841 (class 0 OID 25330)
-- Dependencies: 218
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (user_id, full_name, email, password_hash, role, created_at) FROM stdin;
1	admin	admin@library.com	scrypt:32768:8:1$JVYoVFHBIGR1eEsk$ea66f1c38ccafddc7b3f77a2c2c7a9f704bd6bedb6483b0efc95870effff5c7243452db4830cb5f0429fd6e2ee014982f6cdd5c51240274cb61b88f3306b89e6	staff	2025-10-30 02:22:35.785498
2	fizza	fizza@library.com	scrypt:32768:8:1$A4bhGxbpqdY2HjPS$b8b0fc15386b5c6039298a660e99884f54066d448ffb59b612a7af0db68b19820453f08401b473f3bd5e0ad111d2a9faae4989426cdaf2ba259822c499624edd	member	2025-10-30 02:23:44.181302
3	Burhan Ali	burhan@library.com	scrypt:32768:8:1$OuIDXRRy11zS92bb$e9415d3c5d629a97c63db875fcea63a1ba0009501326b7c3aad534aca34fb80675f1924edf1332491390b05cae5381bb2a920393943c2f22135c840eff388fae	member	2025-10-30 10:15:13.935647
4	Ali Raza	ali@library.com	scrypt:32768:8:1$eozLLoOtIWRRzh1P$381b55bccad82182388a1c426cbbab09358af256837547538906a66b5544c2556266e4f8159fe8985c0d32f95a2322f4c9a76adb759987e10261d9fceb6027f4	member	2025-10-30 10:20:28.669385
5	Misbah shoukat	misbah@gmail.com	scrypt:32768:8:1$R3mKxc273loEHf84$484756b8ffab66ee42ce322120b461578e6704d94687c6e212d9c49cd272f3b2bb4e67bb70cc20f3fcf66fc1d54bdd3b21cbe5f933c3f8f5b15c3ed8c19236af	member	2025-11-04 22:25:36.609765
6	marghoob ahmed	abc@uoh.edu.pk	scrypt:32768:8:1$p2uSqLHkgFWJzT86$00ead1c009225f706246834208a0ad21970a6c18df115cd83cd142dc2e57ac9068eae367c10f5478c8cbf62bee2e1781c5100d1a586d959de39263dcf723da2f	member	2025-11-04 23:07:47.310747
7	Ahmad	kazmi@gmail.com	scrypt:32768:8:1$SnR4mRpcUBDbzk3u$d56a88a28efe11c38daf3c0796412785821d3e97269583bf0cb7a25a49e4d29c9e69fde0f5efd687b8f603c1ea48dd19a991b6a638319125afacf4edbce2d6b6	member	2025-11-05 07:35:48.466811
9	komal	komal@gmail.com	scrypt:32768:8:1$uzxELXUEL1YMNXGD$1c3cf9af1b67886b4b945e09e05521fa1994ce4794c5a3f13ab3f2e162db81836a3f0b140eedab326e2a4b6b65143968193d9268851ce074f427b548e5a28954	member	2025-11-05 07:36:56.076751
10	shazad ahmed	shazad@gmail.com	scrypt:32768:8:1$pTO10BqpAzR8WLFt$39af2b069d70bef1da489d77faf88575e131bc590b728cf65ae25806b7255b669de7934fc3816f33b13f6a44851cfa235ec6a0f875bb58a35fb0f9dacf2c2adf	member	2025-11-07 05:52:49.556189
\.


--
-- TOC entry 4860 (class 0 OID 0)
-- Dependencies: 223
-- Name: book_book_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.book_book_id_seq', 29, true);


--
-- TOC entry 4861 (class 0 OID 0)
-- Dependencies: 225
-- Name: borrow_borrow_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.borrow_borrow_id_seq', 29, true);


--
-- TOC entry 4862 (class 0 OID 0)
-- Dependencies: 219
-- Name: category_category_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.category_category_id_seq', 13, true);


--
-- TOC entry 4863 (class 0 OID 0)
-- Dependencies: 221
-- Name: publisher_publisher_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.publisher_publisher_id_seq', 7, true);


--
-- TOC entry 4864 (class 0 OID 0)
-- Dependencies: 217
-- Name: users_user_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_user_id_seq', 10, true);


--
-- TOC entry 4687 (class 2606 OID 25375)
-- Name: book book_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.book
    ADD CONSTRAINT book_pkey PRIMARY KEY (book_id);


--
-- TOC entry 4689 (class 2606 OID 25399)
-- Name: borrow borrow_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.borrow
    ADD CONSTRAINT borrow_pkey PRIMARY KEY (borrow_id);


--
-- TOC entry 4679 (class 2606 OID 25352)
-- Name: category category_category_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.category
    ADD CONSTRAINT category_category_name_key UNIQUE (category_name);


--
-- TOC entry 4681 (class 2606 OID 25350)
-- Name: category category_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.category
    ADD CONSTRAINT category_pkey PRIMARY KEY (category_id);


--
-- TOC entry 4683 (class 2606 OID 25361)
-- Name: publisher publisher_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.publisher
    ADD CONSTRAINT publisher_pkey PRIMARY KEY (publisher_id);


--
-- TOC entry 4685 (class 2606 OID 25363)
-- Name: publisher publisher_publisher_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.publisher
    ADD CONSTRAINT publisher_publisher_name_key UNIQUE (publisher_name);


--
-- TOC entry 4675 (class 2606 OID 25341)
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- TOC entry 4677 (class 2606 OID 25339)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);


--
-- TOC entry 4690 (class 2606 OID 25386)
-- Name: book book_added_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.book
    ADD CONSTRAINT book_added_by_fkey FOREIGN KEY (added_by) REFERENCES public.users(user_id);


--
-- TOC entry 4691 (class 2606 OID 25376)
-- Name: book book_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.book
    ADD CONSTRAINT book_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.category(category_id) ON DELETE SET NULL;


--
-- TOC entry 4692 (class 2606 OID 25381)
-- Name: book book_publisher_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.book
    ADD CONSTRAINT book_publisher_id_fkey FOREIGN KEY (publisher_id) REFERENCES public.publisher(publisher_id) ON DELETE SET NULL;


--
-- TOC entry 4693 (class 2606 OID 25405)
-- Name: borrow borrow_book_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.borrow
    ADD CONSTRAINT borrow_book_id_fkey FOREIGN KEY (book_id) REFERENCES public.book(book_id);


--
-- TOC entry 4694 (class 2606 OID 25400)
-- Name: borrow borrow_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.borrow
    ADD CONSTRAINT borrow_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id);


-- Completed on 2025-11-22 08:49:22

--
-- PostgreSQL database dump complete
--

