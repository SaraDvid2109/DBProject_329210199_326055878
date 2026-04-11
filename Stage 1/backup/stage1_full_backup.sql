--
-- PostgreSQL database dump
--

\restrict lgNwb8LAxGpFmWWG0M9EmFhkfclW2Fip20NbKhBgtWHNRoA1J7rDKuOyHVdPTsA

-- Dumped from database version 18.3
-- Dumped by pg_dump version 18.1

-- Started on 2026-03-29 22:11:14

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

--
-- TOC entry 226 (class 1255 OID 16808)
-- Name: update_order_totals(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.update_order_totals() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE stock_orders
    SET total_amount = (
        SELECT COALESCE(SUM((quantity * unit_cost) * (1 - (discount_percent / 100.0))), 0)
        FROM order_items
        WHERE order_id = COALESCE(NEW.order_id, OLD.order_id)
    ),
    total_items_count = (
        SELECT COALESCE(SUM(quantity), 0)
        FROM order_items
        WHERE order_id = COALESCE(NEW.order_id, OLD.order_id)
    )
    WHERE order_id = COALESCE(NEW.order_id, OLD.order_id);
    
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.update_order_totals() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 220 (class 1259 OID 16551)
-- Name: category; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.category (
    c_id numeric(5,0) NOT NULL,
    c_name character varying(100)
);


ALTER TABLE public.category OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 16604)
-- Name: order_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_items (
    order_items_id numeric(5,0) NOT NULL,
    unit_cost numeric(10,2),
    quantity numeric(5,0),
    discount_percent numeric(5,0),
    item_remarks json,
    order_id numeric(5,0),
    v_id numeric(5,0)
);


ALTER TABLE public.order_items OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 16570)
-- Name: product_variants; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_variants (
    v_id numeric(5,0) NOT NULL,
    v_size character varying(5),
    v_color character varying(50),
    body_category character varying(50),
    fit_type character varying(50),
    quantity_on_hand numeric(5,0),
    last_date date,
    p_id numeric(5,0),
    w_id numeric(5,0)
);


ALTER TABLE public.product_variants OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 16557)
-- Name: products; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.products (
    p_id numeric(5,0) NOT NULL,
    p_name character varying(100),
    p_brand character varying(100),
    p_description json,
    p_price numeric(10,2),
    c_id numeric(5,0)
);


ALTER TABLE public.products OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 16593)
-- Name: stock_orders; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.stock_orders (
    order_id numeric(5,0) NOT NULL,
    order_date date,
    order_status character varying(50),
    expected_delivery date,
    s_id numeric(5,0),
    total_amount numeric(12,2) DEFAULT 0,
    total_items_count integer DEFAULT 0
);


ALTER TABLE public.stock_orders OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 16586)
-- Name: suppliers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.suppliers (
    s_id numeric(5,0) NOT NULL,
    s_address character varying(150),
    s_name character varying(100),
    s_email character varying(100),
    s_phone character varying(20) NOT NULL
);


ALTER TABLE public.suppliers OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 16545)
-- Name: warehouses; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.warehouses (
    w_id numeric(5,0) NOT NULL,
    w_location character varying(100),
    capacity numeric(5,0),
    w_phone character varying(20),
    manager_name character varying(100)
);


ALTER TABLE public.warehouses OWNER TO postgres;

--
-- TOC entry 5051 (class 0 OID 16551)
-- Dependencies: 220
-- Data for Name: category; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.category (c_id, c_name) FROM stdin;
1	T-Shirts
2	Jeans
3	Dresses
4	Jackets & Coats
5	Activewear
6	Swimwear
7	Underwear
8	Shoes
9	Accessories
10	Suits
11	Skirts
12	Knitwear
13	Sleepwear
14	Bags
15	Jewelry
\.


--
-- TOC entry 5056 (class 0 OID 16604)
-- Dependencies: 225
-- Data for Name: order_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_items (order_items_id, unit_cost, quantity, discount_percent, item_remarks, order_id, v_id) FROM stdin;
1	151.67	7	40	{"brand": "Levi s"}	1	10000
2	151.67	7	40	{"brand": "Levi s"}	1	10001
3	198.17	5	0	{"brand": "Levi s"}	1	10060
4	198.17	15	0	{"brand": "Levi s"}	1	10061
5	198.17	15	0	{"brand": "Levi s"}	1	10062
6	198.17	5	0	{"brand": "Levi s"}	1	10063
7	198.17	5	0	{"brand": "Levi s"}	1	10064
8	198.17	15	0	{"brand": "Levi s"}	1	10065
9	198.17	15	0	{"brand": "Levi s"}	1	10066
10	198.17	5	0	{"brand": "Levi s"}	1	10067
11	245.64	4	0	{"brand": "Levi s"}	1	10096
12	245.64	12	0	{"brand": "Levi s"}	1	10097
13	245.64	12	0	{"brand": "Levi s"}	1	10098
14	245.64	4	0	{"brand": "Levi s"}	1	10099
15	245.64	4	0	{"brand": "Levi s"}	1	10100
16	245.64	12	0	{"brand": "Levi s"}	1	10101
17	245.64	12	0	{"brand": "Levi s"}	1	10102
18	245.64	4	0	{"brand": "Levi s"}	1	10103
19	154.98	7	0	{"brand": "Levi s"}	1	10104
20	154.98	21	0	{"brand": "Levi s"}	1	10105
21	154.98	21	0	{"brand": "Levi s"}	1	10106
22	154.98	7	0	{"brand": "Levi s"}	1	10107
23	154.98	7	0	{"brand": "Levi s"}	1	10108
24	154.98	21	0	{"brand": "Levi s"}	1	10109
25	154.98	21	0	{"brand": "Levi s"}	1	10110
26	154.98	7	0	{"brand": "Levi s"}	1	10111
27	149.69	7	10	{"brand": "Levi s"}	1	10128
28	149.69	7	10	{"brand": "Levi s"}	1	10129
29	149.69	7	10	{"brand": "Levi s"}	1	10130
30	149.69	7	10	{"brand": "Levi s"}	1	10131
31	149.69	7	10	{"brand": "Levi s"}	1	10132
32	149.69	7	10	{"brand": "Levi s"}	1	10133
33	40.97	7	0	{"brand": "Gucci"}	2	10192
34	40.97	21	0	{"brand": "Gucci"}	2	10193
35	40.97	21	0	{"brand": "Gucci"}	2	10194
36	40.97	7	0	{"brand": "Gucci"}	2	10195
37	40.97	7	0	{"brand": "Gucci"}	2	10196
38	40.97	21	0	{"brand": "Gucci"}	2	10197
39	40.97	21	0	{"brand": "Gucci"}	2	10198
40	40.97	7	0	{"brand": "Gucci"}	2	10199
41	144.22	5	5	{"brand": "Gucci"}	2	10200
42	144.22	5	5	{"brand": "Gucci"}	2	10201
43	144.22	5	5	{"brand": "Gucci"}	2	10202
44	144.22	5	5	{"brand": "Gucci"}	2	10203
45	144.22	5	5	{"brand": "Gucci"}	2	10204
46	144.22	5	5	{"brand": "Gucci"}	2	10205
47	114.66	3	7	{"brand": "Gucci"}	2	10220
48	114.66	9	7	{"brand": "Gucci"}	2	10221
49	114.66	9	7	{"brand": "Gucci"}	2	10222
50	114.66	3	7	{"brand": "Gucci"}	2	10223
51	114.66	3	7	{"brand": "Gucci"}	2	10224
52	114.66	9	7	{"brand": "Gucci"}	2	10225
53	114.66	9	7	{"brand": "Gucci"}	2	10226
54	114.66	3	7	{"brand": "Gucci"}	2	10227
55	180.30	5	0	{"brand": "Gucci"}	2	10454
56	180.30	15	0	{"brand": "Gucci"}	2	10455
57	180.30	15	0	{"brand": "Gucci"}	2	10456
58	180.30	5	0	{"brand": "Gucci"}	2	10457
59	180.30	5	0	{"brand": "Gucci"}	2	10458
60	180.30	15	0	{"brand": "Gucci"}	2	10459
61	180.30	15	0	{"brand": "Gucci"}	2	10460
62	180.30	5	0	{"brand": "Gucci"}	2	10461
63	307.41	6	0	{"brand": "Gucci"}	2	10594
64	307.41	18	0	{"brand": "Gucci"}	2	10595
65	307.41	18	0	{"brand": "Gucci"}	2	10596
66	307.41	6	0	{"brand": "Gucci"}	2	10597
67	307.41	6	0	{"brand": "Gucci"}	2	10598
68	307.41	18	0	{"brand": "Gucci"}	2	10599
69	307.41	18	0	{"brand": "Gucci"}	2	10600
70	307.41	6	0	{"brand": "Gucci"}	2	10601
71	303.70	5	10	{"brand": "Uniqlo"}	3	10002
72	303.70	15	10	{"brand": "Uniqlo"}	3	10003
73	303.70	15	10	{"brand": "Uniqlo"}	3	10004
74	303.70	5	10	{"brand": "Uniqlo"}	3	10005
75	303.70	5	10	{"brand": "Uniqlo"}	3	10006
76	303.70	15	10	{"brand": "Uniqlo"}	3	10007
77	303.70	15	10	{"brand": "Uniqlo"}	3	10008
78	303.70	5	10	{"brand": "Uniqlo"}	3	10009
79	465.84	2	0	{"brand": "Uniqlo"}	3	10024
80	465.84	2	0	{"brand": "Uniqlo"}	3	10025
81	465.84	2	0	{"brand": "Uniqlo"}	3	10026
82	465.84	2	0	{"brand": "Uniqlo"}	3	10027
83	465.84	2	0	{"brand": "Uniqlo"}	3	10028
84	465.84	2	0	{"brand": "Uniqlo"}	3	10029
85	223.21	2	0	{"brand": "Uniqlo"}	3	10090
86	223.21	2	0	{"brand": "Uniqlo"}	3	10091
87	223.21	2	0	{"brand": "Uniqlo"}	3	10092
88	223.21	2	0	{"brand": "Uniqlo"}	3	10093
89	223.21	2	0	{"brand": "Uniqlo"}	3	10094
90	223.21	2	0	{"brand": "Uniqlo"}	3	10095
91	100.62	7	0	{"brand": "Uniqlo"}	3	10126
92	100.62	7	0	{"brand": "Uniqlo"}	3	10127
93	230.16	21	29	{"brand": "Uniqlo"}	3	10148
94	230.16	7	29	{"brand": "Uniqlo"}	3	10149
95	230.16	7	29	{"brand": "Uniqlo"}	3	10150
96	230.16	21	29	{"brand": "Uniqlo"}	3	10151
97	230.16	7	29	{"brand": "Uniqlo"}	3	10152
98	230.16	7	29	{"brand": "Uniqlo"}	3	10153
99	89.51	6	0	{"brand": "Nike"}	4	10082
100	89.51	18	0	{"brand": "Nike"}	4	10083
101	89.51	18	0	{"brand": "Nike"}	4	10084
102	89.51	6	0	{"brand": "Nike"}	4	10085
103	89.51	6	0	{"brand": "Nike"}	4	10086
104	89.51	18	0	{"brand": "Nike"}	4	10087
105	89.51	18	0	{"brand": "Nike"}	4	10088
106	89.51	6	0	{"brand": "Nike"}	4	10089
107	235.58	21	35	{"brand": "Nike"}	4	10154
108	235.58	7	35	{"brand": "Nike"}	4	10155
109	235.58	7	35	{"brand": "Nike"}	4	10156
110	235.58	21	35	{"brand": "Nike"}	4	10157
111	235.58	7	35	{"brand": "Nike"}	4	10158
112	235.58	7	35	{"brand": "Nike"}	4	10159
113	325.68	8	7	{"brand": "Nike"}	4	10168
114	325.68	24	7	{"brand": "Nike"}	4	10169
115	325.68	24	7	{"brand": "Nike"}	4	10170
116	325.68	8	7	{"brand": "Nike"}	4	10171
117	325.68	8	7	{"brand": "Nike"}	4	10172
118	325.68	24	7	{"brand": "Nike"}	4	10173
119	325.68	24	7	{"brand": "Nike"}	4	10174
120	325.68	8	7	{"brand": "Nike"}	4	10175
121	188.14	8	8	{"brand": "Nike"}	4	10228
122	188.14	24	8	{"brand": "Nike"}	4	10229
123	188.14	24	8	{"brand": "Nike"}	4	10230
124	188.14	8	8	{"brand": "Nike"}	4	10231
125	188.14	8	8	{"brand": "Nike"}	4	10232
126	188.14	24	8	{"brand": "Nike"}	4	10233
127	188.14	24	8	{"brand": "Nike"}	4	10234
128	188.14	8	8	{"brand": "Nike"}	4	10235
129	195.55	6	0	{"brand": "Nike"}	4	10330
130	195.55	2	0	{"brand": "Nike"}	4	10331
131	195.55	2	0	{"brand": "Nike"}	4	10332
132	195.55	6	0	{"brand": "Nike"}	4	10333
133	195.55	2	0	{"brand": "Nike"}	4	10334
134	195.55	2	0	{"brand": "Nike"}	4	10335
135	325.12	2	0	{"brand": "Gap"}	5	10018
136	325.12	2	0	{"brand": "Gap"}	5	10019
137	325.12	2	0	{"brand": "Gap"}	5	10020
138	325.12	2	0	{"brand": "Gap"}	5	10021
139	325.12	2	0	{"brand": "Gap"}	5	10022
140	325.12	2	0	{"brand": "Gap"}	5	10023
141	403.31	3	0	{"brand": "Gap"}	5	10074
142	403.31	9	0	{"brand": "Gap"}	5	10075
143	403.31	9	0	{"brand": "Gap"}	5	10076
144	403.31	3	0	{"brand": "Gap"}	5	10077
145	403.31	3	0	{"brand": "Gap"}	5	10078
146	403.31	9	0	{"brand": "Gap"}	5	10079
147	403.31	9	0	{"brand": "Gap"}	5	10080
148	403.31	3	0	{"brand": "Gap"}	5	10081
149	163.11	5	0	{"brand": "Gap"}	5	10134
150	163.11	15	0	{"brand": "Gap"}	5	10135
151	163.11	15	0	{"brand": "Gap"}	5	10136
152	163.11	5	0	{"brand": "Gap"}	5	10137
153	163.11	5	0	{"brand": "Gap"}	5	10138
154	163.11	15	0	{"brand": "Gap"}	5	10139
155	163.11	15	0	{"brand": "Gap"}	5	10140
156	163.11	5	0	{"brand": "Gap"}	5	10141
157	312.99	2	6	{"brand": "Gap"}	5	10310
158	312.99	2	6	{"brand": "Gap"}	5	10311
159	95.00	7	0	{"brand": "Gap"}	5	10414
160	95.00	7	0	{"brand": "Gap"}	5	10415
161	301.21	7	0	{"brand": "Zara"}	6	10250
162	301.21	7	0	{"brand": "Zara"}	6	10251
163	301.21	7	0	{"brand": "Zara"}	6	10252
164	301.21	7	0	{"brand": "Zara"}	6	10253
165	301.21	7	0	{"brand": "Zara"}	6	10254
166	301.21	7	0	{"brand": "Zara"}	6	10255
167	307.44	7	0	{"brand": "Zara"}	6	10360
168	307.44	7	0	{"brand": "Zara"}	6	10361
169	307.44	7	0	{"brand": "Zara"}	6	10362
170	307.44	7	0	{"brand": "Zara"}	6	10363
171	307.44	7	0	{"brand": "Zara"}	6	10364
172	307.44	7	0	{"brand": "Zara"}	6	10365
173	154.56	6	0	{"brand": "Zara"}	6	10396
174	154.56	6	0	{"brand": "Zara"}	6	10397
175	189.61	5	0	{"brand": "Zara"}	6	10480
176	189.61	5	0	{"brand": "Zara"}	6	10481
177	189.61	5	0	{"brand": "Zara"}	6	10482
178	189.61	5	0	{"brand": "Zara"}	6	10483
179	189.61	5	0	{"brand": "Zara"}	6	10484
180	189.61	5	0	{"brand": "Zara"}	6	10485
181	307.32	6	0	{"brand": "Zara"}	6	10502
182	307.32	18	0	{"brand": "Zara"}	6	10503
183	307.32	18	0	{"brand": "Zara"}	6	10504
184	307.32	6	0	{"brand": "Zara"}	6	10505
185	307.32	6	0	{"brand": "Zara"}	6	10506
186	307.32	18	0	{"brand": "Zara"}	6	10507
187	307.32	18	0	{"brand": "Zara"}	6	10508
188	307.32	6	0	{"brand": "Zara"}	6	10509
189	69.51	7	15	{"brand": "H&M"}	7	10010
190	69.51	21	15	{"brand": "H&M"}	7	10011
191	69.51	21	15	{"brand": "H&M"}	7	10012
192	69.51	7	15	{"brand": "H&M"}	7	10013
193	69.51	7	15	{"brand": "H&M"}	7	10014
194	69.51	21	15	{"brand": "H&M"}	7	10015
195	69.51	21	15	{"brand": "H&M"}	7	10016
196	69.51	7	15	{"brand": "H&M"}	7	10017
197	458.84	5	0	{"brand": "H&M"}	7	10046
198	458.84	5	0	{"brand": "H&M"}	7	10047
199	458.84	5	0	{"brand": "H&M"}	7	10048
200	458.84	5	0	{"brand": "H&M"}	7	10049
201	458.84	5	0	{"brand": "H&M"}	7	10050
202	458.84	5	0	{"brand": "H&M"}	7	10051
203	341.49	6	0	{"brand": "H&M"}	7	10118
204	341.49	18	0	{"brand": "H&M"}	7	10119
205	341.49	18	0	{"brand": "H&M"}	7	10120
206	341.49	6	0	{"brand": "H&M"}	7	10121
207	341.49	6	0	{"brand": "H&M"}	7	10122
208	341.49	18	0	{"brand": "H&M"}	7	10123
209	341.49	18	0	{"brand": "H&M"}	7	10124
210	341.49	6	0	{"brand": "H&M"}	7	10125
211	62.10	5	0	{"brand": "H&M"}	7	10142
212	62.10	5	0	{"brand": "H&M"}	7	10143
213	62.10	5	0	{"brand": "H&M"}	7	10144
214	62.10	5	0	{"brand": "H&M"}	7	10145
215	62.10	5	0	{"brand": "H&M"}	7	10146
216	62.10	5	0	{"brand": "H&M"}	7	10147
217	338.07	8	20	{"brand": "H&M"}	7	10206
218	338.07	24	20	{"brand": "H&M"}	7	10207
219	338.07	24	20	{"brand": "H&M"}	7	10208
220	338.07	8	20	{"brand": "H&M"}	7	10209
221	338.07	8	20	{"brand": "H&M"}	7	10210
222	338.07	24	20	{"brand": "H&M"}	7	10211
223	338.07	24	20	{"brand": "H&M"}	7	10212
224	338.07	8	20	{"brand": "H&M"}	7	10213
225	292.99	5	0	{"brand": "Adidas"}	8	10068
226	292.99	5	0	{"brand": "Adidas"}	8	10069
227	292.99	5	0	{"brand": "Adidas"}	8	10070
228	292.99	5	0	{"brand": "Adidas"}	8	10071
229	292.99	5	0	{"brand": "Adidas"}	8	10072
230	292.99	5	0	{"brand": "Adidas"}	8	10073
231	431.66	4	0	{"brand": "Adidas"}	8	10112
232	431.66	4	0	{"brand": "Adidas"}	8	10113
233	431.66	4	0	{"brand": "Adidas"}	8	10114
234	431.66	4	0	{"brand": "Adidas"}	8	10115
235	431.66	4	0	{"brand": "Adidas"}	8	10116
236	431.66	4	0	{"brand": "Adidas"}	8	10117
237	405.32	2	0	{"brand": "Adidas"}	8	10160
238	405.32	6	0	{"brand": "Adidas"}	8	10161
239	405.32	6	0	{"brand": "Adidas"}	8	10162
240	405.32	2	0	{"brand": "Adidas"}	8	10163
241	405.32	2	0	{"brand": "Adidas"}	8	10164
242	405.32	6	0	{"brand": "Adidas"}	8	10165
243	405.32	6	0	{"brand": "Adidas"}	8	10166
244	405.32	2	0	{"brand": "Adidas"}	8	10167
245	276.94	4	0	{"brand": "Adidas"}	8	10286
246	276.94	12	0	{"brand": "Adidas"}	8	10287
247	276.94	12	0	{"brand": "Adidas"}	8	10288
248	276.94	4	0	{"brand": "Adidas"}	8	10289
249	276.94	4	0	{"brand": "Adidas"}	8	10290
250	276.94	12	0	{"brand": "Adidas"}	8	10291
251	276.94	12	0	{"brand": "Adidas"}	8	10292
252	276.94	4	0	{"brand": "Adidas"}	8	10293
253	298.66	2	11	{"brand": "Adidas"}	8	10294
254	298.66	6	11	{"brand": "Adidas"}	8	10295
255	298.66	6	11	{"brand": "Adidas"}	8	10296
256	298.66	2	11	{"brand": "Adidas"}	8	10297
257	298.66	2	11	{"brand": "Adidas"}	8	10298
258	298.66	6	11	{"brand": "Adidas"}	8	10299
259	298.66	6	11	{"brand": "Adidas"}	8	10300
260	298.66	2	11	{"brand": "Adidas"}	8	10301
261	40.97	7	0	{"brand": "Gucci"}	9	10192
262	40.97	21	0	{"brand": "Gucci"}	9	10193
263	40.97	21	0	{"brand": "Gucci"}	9	10194
264	40.97	7	0	{"brand": "Gucci"}	9	10195
265	40.97	7	0	{"brand": "Gucci"}	9	10196
266	40.97	21	0	{"brand": "Gucci"}	9	10197
267	40.97	21	0	{"brand": "Gucci"}	9	10198
268	40.97	7	0	{"brand": "Gucci"}	9	10199
269	144.22	8	0	{"brand": "Gucci"}	9	10200
270	144.22	8	0	{"brand": "Gucci"}	9	10201
271	144.22	8	0	{"brand": "Gucci"}	9	10202
272	144.22	8	0	{"brand": "Gucci"}	9	10203
273	144.22	8	0	{"brand": "Gucci"}	9	10204
274	144.22	8	0	{"brand": "Gucci"}	9	10205
275	114.66	6	8	{"brand": "Gucci"}	9	10220
276	114.66	18	8	{"brand": "Gucci"}	9	10221
277	114.66	18	8	{"brand": "Gucci"}	9	10222
278	114.66	6	8	{"brand": "Gucci"}	9	10223
279	114.66	6	8	{"brand": "Gucci"}	9	10224
280	114.66	18	8	{"brand": "Gucci"}	9	10225
281	114.66	18	8	{"brand": "Gucci"}	9	10226
282	114.66	6	8	{"brand": "Gucci"}	9	10227
283	180.30	8	0	{"brand": "Gucci"}	9	10454
284	180.30	24	0	{"brand": "Gucci"}	9	10455
285	180.30	24	0	{"brand": "Gucci"}	9	10456
286	180.30	8	0	{"brand": "Gucci"}	9	10457
287	180.30	8	0	{"brand": "Gucci"}	9	10458
288	180.30	24	0	{"brand": "Gucci"}	9	10459
289	180.30	24	0	{"brand": "Gucci"}	9	10460
290	180.30	8	0	{"brand": "Gucci"}	9	10461
291	307.41	7	0	{"brand": "Gucci"}	9	10594
292	307.41	21	0	{"brand": "Gucci"}	9	10595
293	307.41	21	0	{"brand": "Gucci"}	9	10596
294	307.41	7	0	{"brand": "Gucci"}	9	10597
295	307.41	7	0	{"brand": "Gucci"}	9	10598
296	307.41	21	0	{"brand": "Gucci"}	9	10599
297	307.41	21	0	{"brand": "Gucci"}	9	10600
298	307.41	7	0	{"brand": "Gucci"}	9	10601
299	40.97	8	0	{"brand": "Gucci"}	10	10192
300	40.97	24	0	{"brand": "Gucci"}	10	10193
301	40.97	24	0	{"brand": "Gucci"}	10	10194
302	40.97	8	0	{"brand": "Gucci"}	10	10195
303	40.97	8	0	{"brand": "Gucci"}	10	10196
304	40.97	24	0	{"brand": "Gucci"}	10	10197
305	40.97	24	0	{"brand": "Gucci"}	10	10198
306	40.97	8	0	{"brand": "Gucci"}	10	10199
307	144.22	6	0	{"brand": "Gucci"}	10	10200
308	144.22	6	0	{"brand": "Gucci"}	10	10201
309	144.22	6	0	{"brand": "Gucci"}	10	10202
310	144.22	6	0	{"brand": "Gucci"}	10	10203
311	144.22	6	0	{"brand": "Gucci"}	10	10204
312	144.22	6	0	{"brand": "Gucci"}	10	10205
313	114.66	8	0	{"brand": "Gucci"}	10	10220
314	114.66	24	0	{"brand": "Gucci"}	10	10221
315	114.66	24	0	{"brand": "Gucci"}	10	10222
316	114.66	8	0	{"brand": "Gucci"}	10	10223
317	114.66	8	0	{"brand": "Gucci"}	10	10224
318	114.66	24	0	{"brand": "Gucci"}	10	10225
319	114.66	24	0	{"brand": "Gucci"}	10	10226
320	114.66	8	0	{"brand": "Gucci"}	10	10227
321	180.30	3	0	{"brand": "Gucci"}	10	10454
322	180.30	9	0	{"brand": "Gucci"}	10	10455
323	180.30	9	0	{"brand": "Gucci"}	10	10456
324	180.30	3	0	{"brand": "Gucci"}	10	10457
325	180.30	3	0	{"brand": "Gucci"}	10	10458
326	180.30	9	0	{"brand": "Gucci"}	10	10459
327	180.30	9	0	{"brand": "Gucci"}	10	10460
328	180.30	3	0	{"brand": "Gucci"}	10	10461
329	307.41	7	13	{"brand": "Gucci"}	10	10594
330	307.41	21	13	{"brand": "Gucci"}	10	10595
331	307.41	21	13	{"brand": "Gucci"}	10	10596
332	307.41	7	13	{"brand": "Gucci"}	10	10597
333	307.41	7	13	{"brand": "Gucci"}	10	10598
334	307.41	21	13	{"brand": "Gucci"}	10	10599
335	307.41	21	13	{"brand": "Gucci"}	10	10600
336	307.41	7	13	{"brand": "Gucci"}	10	10601
337	69.51	5	0	{"brand": "H&M"}	11	10010
338	69.51	15	0	{"brand": "H&M"}	11	10011
339	69.51	15	0	{"brand": "H&M"}	11	10012
340	69.51	5	0	{"brand": "H&M"}	11	10013
341	69.51	5	0	{"brand": "H&M"}	11	10014
342	69.51	15	0	{"brand": "H&M"}	11	10015
343	69.51	15	0	{"brand": "H&M"}	11	10016
344	69.51	5	0	{"brand": "H&M"}	11	10017
345	458.84	8	13	{"brand": "H&M"}	11	10046
346	458.84	8	13	{"brand": "H&M"}	11	10047
347	458.84	8	13	{"brand": "H&M"}	11	10048
348	458.84	8	13	{"brand": "H&M"}	11	10049
349	458.84	8	13	{"brand": "H&M"}	11	10050
350	458.84	8	13	{"brand": "H&M"}	11	10051
351	341.49	4	0	{"brand": "H&M"}	11	10118
352	341.49	12	0	{"brand": "H&M"}	11	10119
353	341.49	12	0	{"brand": "H&M"}	11	10120
354	341.49	4	0	{"brand": "H&M"}	11	10121
355	341.49	4	0	{"brand": "H&M"}	11	10122
356	341.49	12	0	{"brand": "H&M"}	11	10123
357	341.49	12	0	{"brand": "H&M"}	11	10124
358	341.49	4	0	{"brand": "H&M"}	11	10125
359	62.10	5	0	{"brand": "H&M"}	11	10142
360	62.10	5	0	{"brand": "H&M"}	11	10143
361	62.10	5	0	{"brand": "H&M"}	11	10144
362	62.10	5	0	{"brand": "H&M"}	11	10145
363	62.10	5	0	{"brand": "H&M"}	11	10146
364	62.10	5	0	{"brand": "H&M"}	11	10147
365	338.07	8	0	{"brand": "H&M"}	11	10206
366	338.07	24	0	{"brand": "H&M"}	11	10207
367	338.07	24	0	{"brand": "H&M"}	11	10208
368	338.07	8	0	{"brand": "H&M"}	11	10209
369	338.07	8	0	{"brand": "H&M"}	11	10210
370	338.07	24	0	{"brand": "H&M"}	11	10211
371	338.07	24	0	{"brand": "H&M"}	11	10212
372	338.07	8	0	{"brand": "H&M"}	11	10213
373	151.67	2	0	{"brand": "Levi s"}	12	10000
374	151.67	2	0	{"brand": "Levi s"}	12	10001
375	198.17	7	0	{"brand": "Levi s"}	12	10060
376	198.17	21	0	{"brand": "Levi s"}	12	10061
377	198.17	21	0	{"brand": "Levi s"}	12	10062
378	198.17	7	0	{"brand": "Levi s"}	12	10063
379	198.17	7	0	{"brand": "Levi s"}	12	10064
380	198.17	21	0	{"brand": "Levi s"}	12	10065
381	198.17	21	0	{"brand": "Levi s"}	12	10066
382	198.17	7	0	{"brand": "Levi s"}	12	10067
383	245.64	4	0	{"brand": "Levi s"}	12	10096
384	245.64	12	0	{"brand": "Levi s"}	12	10097
385	245.64	12	0	{"brand": "Levi s"}	12	10098
386	245.64	4	0	{"brand": "Levi s"}	12	10099
387	245.64	4	0	{"brand": "Levi s"}	12	10100
388	245.64	12	0	{"brand": "Levi s"}	12	10101
389	245.64	12	0	{"brand": "Levi s"}	12	10102
390	245.64	4	0	{"brand": "Levi s"}	12	10103
391	154.98	4	0	{"brand": "Levi s"}	12	10104
392	154.98	12	0	{"brand": "Levi s"}	12	10105
393	154.98	12	0	{"brand": "Levi s"}	12	10106
394	154.98	4	0	{"brand": "Levi s"}	12	10107
395	154.98	4	0	{"brand": "Levi s"}	12	10108
396	154.98	12	0	{"brand": "Levi s"}	12	10109
397	154.98	12	0	{"brand": "Levi s"}	12	10110
398	154.98	4	0	{"brand": "Levi s"}	12	10111
399	149.69	2	0	{"brand": "Levi s"}	12	10128
400	149.69	2	0	{"brand": "Levi s"}	12	10129
401	149.69	2	0	{"brand": "Levi s"}	12	10130
402	149.69	2	0	{"brand": "Levi s"}	12	10131
403	149.69	2	0	{"brand": "Levi s"}	12	10132
404	149.69	2	0	{"brand": "Levi s"}	12	10133
405	40.97	8	0	{"brand": "Gucci"}	13	10192
406	40.97	24	0	{"brand": "Gucci"}	13	10193
407	40.97	24	0	{"brand": "Gucci"}	13	10194
408	40.97	8	0	{"brand": "Gucci"}	13	10195
409	40.97	8	0	{"brand": "Gucci"}	13	10196
410	40.97	24	0	{"brand": "Gucci"}	13	10197
411	40.97	24	0	{"brand": "Gucci"}	13	10198
412	40.97	8	0	{"brand": "Gucci"}	13	10199
413	144.22	3	0	{"brand": "Gucci"}	13	10200
414	144.22	3	0	{"brand": "Gucci"}	13	10201
415	144.22	3	0	{"brand": "Gucci"}	13	10202
416	144.22	3	0	{"brand": "Gucci"}	13	10203
417	144.22	3	0	{"brand": "Gucci"}	13	10204
418	144.22	3	0	{"brand": "Gucci"}	13	10205
419	114.66	6	0	{"brand": "Gucci"}	13	10220
420	114.66	18	0	{"brand": "Gucci"}	13	10221
421	114.66	18	0	{"brand": "Gucci"}	13	10222
422	114.66	6	0	{"brand": "Gucci"}	13	10223
423	114.66	6	0	{"brand": "Gucci"}	13	10224
424	114.66	18	0	{"brand": "Gucci"}	13	10225
425	114.66	18	0	{"brand": "Gucci"}	13	10226
426	114.66	6	0	{"brand": "Gucci"}	13	10227
427	180.30	6	34	{"brand": "Gucci"}	13	10454
428	180.30	18	34	{"brand": "Gucci"}	13	10455
429	180.30	18	34	{"brand": "Gucci"}	13	10456
430	180.30	6	34	{"brand": "Gucci"}	13	10457
431	180.30	6	34	{"brand": "Gucci"}	13	10458
432	180.30	18	34	{"brand": "Gucci"}	13	10459
433	180.30	18	34	{"brand": "Gucci"}	13	10460
434	180.30	6	34	{"brand": "Gucci"}	13	10461
435	307.41	4	0	{"brand": "Gucci"}	13	10594
436	307.41	12	0	{"brand": "Gucci"}	13	10595
437	307.41	12	0	{"brand": "Gucci"}	13	10596
438	307.41	4	0	{"brand": "Gucci"}	13	10597
439	307.41	4	0	{"brand": "Gucci"}	13	10598
440	307.41	12	0	{"brand": "Gucci"}	13	10599
441	307.41	12	0	{"brand": "Gucci"}	13	10600
442	307.41	4	0	{"brand": "Gucci"}	13	10601
443	325.12	8	0	{"brand": "Gap"}	14	10018
444	325.12	8	0	{"brand": "Gap"}	14	10019
445	325.12	8	0	{"brand": "Gap"}	14	10020
446	325.12	8	0	{"brand": "Gap"}	14	10021
447	325.12	8	0	{"brand": "Gap"}	14	10022
448	325.12	8	0	{"brand": "Gap"}	14	10023
449	403.31	7	29	{"brand": "Gap"}	14	10074
450	403.31	21	29	{"brand": "Gap"}	14	10075
451	403.31	21	29	{"brand": "Gap"}	14	10076
452	403.31	7	29	{"brand": "Gap"}	14	10077
453	403.31	7	29	{"brand": "Gap"}	14	10078
454	403.31	21	29	{"brand": "Gap"}	14	10079
455	403.31	21	29	{"brand": "Gap"}	14	10080
456	403.31	7	29	{"brand": "Gap"}	14	10081
457	163.11	2	0	{"brand": "Gap"}	14	10134
458	163.11	6	0	{"brand": "Gap"}	14	10135
459	163.11	6	0	{"brand": "Gap"}	14	10136
460	163.11	2	0	{"brand": "Gap"}	14	10137
461	163.11	2	0	{"brand": "Gap"}	14	10138
462	163.11	6	0	{"brand": "Gap"}	14	10139
463	163.11	6	0	{"brand": "Gap"}	14	10140
464	163.11	2	0	{"brand": "Gap"}	14	10141
465	312.99	5	0	{"brand": "Gap"}	14	10310
466	312.99	5	0	{"brand": "Gap"}	14	10311
467	95.00	5	0	{"brand": "Gap"}	14	10414
468	95.00	5	0	{"brand": "Gap"}	14	10415
469	65.55	2	8	{"brand": "Diesel"}	15	10038
470	65.55	6	8	{"brand": "Diesel"}	15	10039
471	65.55	6	8	{"brand": "Diesel"}	15	10040
472	65.55	2	8	{"brand": "Diesel"}	15	10041
473	65.55	2	8	{"brand": "Diesel"}	15	10042
474	65.55	6	8	{"brand": "Diesel"}	15	10043
475	65.55	6	8	{"brand": "Diesel"}	15	10044
476	65.55	2	8	{"brand": "Diesel"}	15	10045
477	30.20	7	0	{"brand": "Diesel"}	15	10052
478	30.20	21	0	{"brand": "Diesel"}	15	10053
479	30.20	21	0	{"brand": "Diesel"}	15	10054
480	30.20	7	0	{"brand": "Diesel"}	15	10055
481	30.20	7	0	{"brand": "Diesel"}	15	10056
482	30.20	21	0	{"brand": "Diesel"}	15	10057
483	30.20	21	0	{"brand": "Diesel"}	15	10058
484	30.20	7	0	{"brand": "Diesel"}	15	10059
485	283.79	9	0	{"brand": "Diesel"}	15	10176
486	283.79	3	0	{"brand": "Diesel"}	15	10177
487	283.79	3	0	{"brand": "Diesel"}	15	10178
488	283.79	9	0	{"brand": "Diesel"}	15	10179
489	283.79	3	0	{"brand": "Diesel"}	15	10180
490	283.79	3	0	{"brand": "Diesel"}	15	10181
491	40.62	8	0	{"brand": "Diesel"}	15	10236
492	40.62	24	0	{"brand": "Diesel"}	15	10237
493	40.62	24	0	{"brand": "Diesel"}	15	10238
494	40.62	8	0	{"brand": "Diesel"}	15	10239
495	40.62	8	0	{"brand": "Diesel"}	15	10240
496	40.62	24	0	{"brand": "Diesel"}	15	10241
497	40.62	24	0	{"brand": "Diesel"}	15	10242
498	40.62	8	0	{"brand": "Diesel"}	15	10243
499	360.34	6	8	{"brand": "Diesel"}	15	10264
500	360.34	18	8	{"brand": "Diesel"}	15	10265
501	360.34	18	8	{"brand": "Diesel"}	15	10266
502	360.34	6	8	{"brand": "Diesel"}	15	10267
503	360.34	6	8	{"brand": "Diesel"}	15	10268
504	360.34	18	8	{"brand": "Diesel"}	15	10269
505	360.34	18	8	{"brand": "Diesel"}	15	10270
506	360.34	6	8	{"brand": "Diesel"}	15	10271
507	292.99	8	0	{"brand": "Adidas"}	16	10068
508	292.99	8	0	{"brand": "Adidas"}	16	10069
509	292.99	8	0	{"brand": "Adidas"}	16	10070
510	292.99	8	0	{"brand": "Adidas"}	16	10071
511	292.99	8	0	{"brand": "Adidas"}	16	10072
512	292.99	8	0	{"brand": "Adidas"}	16	10073
513	431.66	4	0	{"brand": "Adidas"}	16	10112
514	431.66	4	0	{"brand": "Adidas"}	16	10113
515	431.66	4	0	{"brand": "Adidas"}	16	10114
516	431.66	4	0	{"brand": "Adidas"}	16	10115
517	431.66	4	0	{"brand": "Adidas"}	16	10116
518	431.66	4	0	{"brand": "Adidas"}	16	10117
519	405.32	7	0	{"brand": "Adidas"}	16	10160
520	405.32	21	0	{"brand": "Adidas"}	16	10161
521	405.32	21	0	{"brand": "Adidas"}	16	10162
522	405.32	7	0	{"brand": "Adidas"}	16	10163
523	405.32	7	0	{"brand": "Adidas"}	16	10164
524	405.32	21	0	{"brand": "Adidas"}	16	10165
525	405.32	21	0	{"brand": "Adidas"}	16	10166
526	405.32	7	0	{"brand": "Adidas"}	16	10167
527	276.94	7	24	{"brand": "Adidas"}	16	10286
528	276.94	21	24	{"brand": "Adidas"}	16	10287
529	276.94	21	24	{"brand": "Adidas"}	16	10288
530	276.94	7	24	{"brand": "Adidas"}	16	10289
531	276.94	7	24	{"brand": "Adidas"}	16	10290
532	276.94	21	24	{"brand": "Adidas"}	16	10291
533	276.94	21	24	{"brand": "Adidas"}	16	10292
534	276.94	7	24	{"brand": "Adidas"}	16	10293
535	298.66	3	0	{"brand": "Adidas"}	16	10294
536	298.66	9	0	{"brand": "Adidas"}	16	10295
537	298.66	9	0	{"brand": "Adidas"}	16	10296
538	298.66	3	0	{"brand": "Adidas"}	16	10297
539	298.66	3	0	{"brand": "Adidas"}	16	10298
540	298.66	9	0	{"brand": "Adidas"}	16	10299
541	298.66	9	0	{"brand": "Adidas"}	16	10300
542	298.66	3	0	{"brand": "Adidas"}	16	10301
543	151.67	7	0	{"brand": "Levi s"}	17	10000
544	151.67	7	0	{"brand": "Levi s"}	17	10001
545	198.17	8	0	{"brand": "Levi s"}	17	10060
546	198.17	24	0	{"brand": "Levi s"}	17	10061
547	198.17	24	0	{"brand": "Levi s"}	17	10062
548	198.17	8	0	{"brand": "Levi s"}	17	10063
549	198.17	8	0	{"brand": "Levi s"}	17	10064
550	198.17	24	0	{"brand": "Levi s"}	17	10065
551	198.17	24	0	{"brand": "Levi s"}	17	10066
552	198.17	8	0	{"brand": "Levi s"}	17	10067
553	245.64	5	40	{"brand": "Levi s"}	17	10096
554	245.64	15	40	{"brand": "Levi s"}	17	10097
555	245.64	15	40	{"brand": "Levi s"}	17	10098
556	245.64	5	40	{"brand": "Levi s"}	17	10099
557	245.64	5	40	{"brand": "Levi s"}	17	10100
558	245.64	15	40	{"brand": "Levi s"}	17	10101
559	245.64	15	40	{"brand": "Levi s"}	17	10102
560	245.64	5	40	{"brand": "Levi s"}	17	10103
561	154.98	7	12	{"brand": "Levi s"}	17	10104
562	154.98	21	12	{"brand": "Levi s"}	17	10105
563	154.98	21	12	{"brand": "Levi s"}	17	10106
564	154.98	7	12	{"brand": "Levi s"}	17	10107
565	154.98	7	12	{"brand": "Levi s"}	17	10108
566	154.98	21	12	{"brand": "Levi s"}	17	10109
567	154.98	21	12	{"brand": "Levi s"}	17	10110
568	154.98	7	12	{"brand": "Levi s"}	17	10111
569	149.69	2	0	{"brand": "Levi s"}	17	10128
570	149.69	2	0	{"brand": "Levi s"}	17	10129
571	149.69	2	0	{"brand": "Levi s"}	17	10130
572	149.69	2	0	{"brand": "Levi s"}	17	10131
573	149.69	2	0	{"brand": "Levi s"}	17	10132
574	149.69	2	0	{"brand": "Levi s"}	17	10133
575	40.97	2	0	{"brand": "Gucci"}	18	10192
576	40.97	6	0	{"brand": "Gucci"}	18	10193
577	40.97	6	0	{"brand": "Gucci"}	18	10194
578	40.97	2	0	{"brand": "Gucci"}	18	10195
579	40.97	2	0	{"brand": "Gucci"}	18	10196
580	40.97	6	0	{"brand": "Gucci"}	18	10197
581	40.97	6	0	{"brand": "Gucci"}	18	10198
582	40.97	2	0	{"brand": "Gucci"}	18	10199
583	144.22	5	0	{"brand": "Gucci"}	18	10200
584	144.22	5	0	{"brand": "Gucci"}	18	10201
585	144.22	5	0	{"brand": "Gucci"}	18	10202
586	144.22	5	0	{"brand": "Gucci"}	18	10203
587	144.22	5	0	{"brand": "Gucci"}	18	10204
588	144.22	5	0	{"brand": "Gucci"}	18	10205
589	114.66	5	0	{"brand": "Gucci"}	18	10220
590	114.66	15	0	{"brand": "Gucci"}	18	10221
591	114.66	15	0	{"brand": "Gucci"}	18	10222
592	114.66	5	0	{"brand": "Gucci"}	18	10223
593	114.66	5	0	{"brand": "Gucci"}	18	10224
594	114.66	15	0	{"brand": "Gucci"}	18	10225
595	114.66	15	0	{"brand": "Gucci"}	18	10226
596	114.66	5	0	{"brand": "Gucci"}	18	10227
597	180.30	8	0	{"brand": "Gucci"}	18	10454
598	180.30	24	0	{"brand": "Gucci"}	18	10455
599	180.30	24	0	{"brand": "Gucci"}	18	10456
600	180.30	8	0	{"brand": "Gucci"}	18	10457
601	180.30	8	0	{"brand": "Gucci"}	18	10458
602	180.30	24	0	{"brand": "Gucci"}	18	10459
603	180.30	24	0	{"brand": "Gucci"}	18	10460
604	180.30	8	0	{"brand": "Gucci"}	18	10461
605	307.41	7	34	{"brand": "Gucci"}	18	10594
606	307.41	21	34	{"brand": "Gucci"}	18	10595
607	307.41	21	34	{"brand": "Gucci"}	18	10596
608	307.41	7	34	{"brand": "Gucci"}	18	10597
609	307.41	7	34	{"brand": "Gucci"}	18	10598
610	307.41	21	34	{"brand": "Gucci"}	18	10599
611	307.41	21	34	{"brand": "Gucci"}	18	10600
612	307.41	7	34	{"brand": "Gucci"}	18	10601
613	292.99	8	0	{"brand": "Adidas"}	19	10068
614	292.99	8	0	{"brand": "Adidas"}	19	10069
615	292.99	8	0	{"brand": "Adidas"}	19	10070
616	292.99	8	0	{"brand": "Adidas"}	19	10071
617	292.99	8	0	{"brand": "Adidas"}	19	10072
618	292.99	8	0	{"brand": "Adidas"}	19	10073
619	431.66	3	0	{"brand": "Adidas"}	19	10112
620	431.66	3	0	{"brand": "Adidas"}	19	10113
621	431.66	3	0	{"brand": "Adidas"}	19	10114
622	431.66	3	0	{"brand": "Adidas"}	19	10115
623	431.66	3	0	{"brand": "Adidas"}	19	10116
624	431.66	3	0	{"brand": "Adidas"}	19	10117
625	405.32	8	0	{"brand": "Adidas"}	19	10160
626	405.32	24	0	{"brand": "Adidas"}	19	10161
627	405.32	24	0	{"brand": "Adidas"}	19	10162
628	405.32	8	0	{"brand": "Adidas"}	19	10163
629	405.32	8	0	{"brand": "Adidas"}	19	10164
630	405.32	24	0	{"brand": "Adidas"}	19	10165
631	405.32	24	0	{"brand": "Adidas"}	19	10166
632	405.32	8	0	{"brand": "Adidas"}	19	10167
633	276.94	8	0	{"brand": "Adidas"}	19	10286
634	276.94	24	0	{"brand": "Adidas"}	19	10287
635	276.94	24	0	{"brand": "Adidas"}	19	10288
636	276.94	8	0	{"brand": "Adidas"}	19	10289
637	276.94	8	0	{"brand": "Adidas"}	19	10290
638	276.94	24	0	{"brand": "Adidas"}	19	10291
639	276.94	24	0	{"brand": "Adidas"}	19	10292
640	276.94	8	0	{"brand": "Adidas"}	19	10293
641	298.66	3	13	{"brand": "Adidas"}	19	10294
642	298.66	9	13	{"brand": "Adidas"}	19	10295
643	298.66	9	13	{"brand": "Adidas"}	19	10296
644	298.66	3	13	{"brand": "Adidas"}	19	10297
645	298.66	3	13	{"brand": "Adidas"}	19	10298
646	298.66	9	13	{"brand": "Adidas"}	19	10299
647	298.66	9	13	{"brand": "Adidas"}	19	10300
648	298.66	3	13	{"brand": "Adidas"}	19	10301
649	40.97	3	0	{"brand": "Gucci"}	20	10192
650	40.97	9	0	{"brand": "Gucci"}	20	10193
651	40.97	9	0	{"brand": "Gucci"}	20	10194
652	40.97	3	0	{"brand": "Gucci"}	20	10195
653	40.97	3	0	{"brand": "Gucci"}	20	10196
654	40.97	9	0	{"brand": "Gucci"}	20	10197
655	40.97	9	0	{"brand": "Gucci"}	20	10198
656	40.97	3	0	{"brand": "Gucci"}	20	10199
657	144.22	7	0	{"brand": "Gucci"}	20	10200
658	144.22	7	0	{"brand": "Gucci"}	20	10201
659	144.22	7	0	{"brand": "Gucci"}	20	10202
660	144.22	7	0	{"brand": "Gucci"}	20	10203
661	144.22	7	0	{"brand": "Gucci"}	20	10204
662	144.22	7	0	{"brand": "Gucci"}	20	10205
663	114.66	5	0	{"brand": "Gucci"}	20	10220
664	114.66	15	0	{"brand": "Gucci"}	20	10221
665	114.66	15	0	{"brand": "Gucci"}	20	10222
666	114.66	5	0	{"brand": "Gucci"}	20	10223
667	114.66	5	0	{"brand": "Gucci"}	20	10224
668	114.66	15	0	{"brand": "Gucci"}	20	10225
669	114.66	15	0	{"brand": "Gucci"}	20	10226
670	114.66	5	0	{"brand": "Gucci"}	20	10227
671	180.30	5	0	{"brand": "Gucci"}	20	10454
672	180.30	15	0	{"brand": "Gucci"}	20	10455
673	180.30	15	0	{"brand": "Gucci"}	20	10456
674	180.30	5	0	{"brand": "Gucci"}	20	10457
675	180.30	5	0	{"brand": "Gucci"}	20	10458
676	180.30	15	0	{"brand": "Gucci"}	20	10459
677	180.30	15	0	{"brand": "Gucci"}	20	10460
678	180.30	5	0	{"brand": "Gucci"}	20	10461
679	307.41	2	0	{"brand": "Gucci"}	20	10594
680	307.41	6	0	{"brand": "Gucci"}	20	10595
681	307.41	6	0	{"brand": "Gucci"}	20	10596
682	307.41	2	0	{"brand": "Gucci"}	20	10597
683	307.41	2	0	{"brand": "Gucci"}	20	10598
684	307.41	6	0	{"brand": "Gucci"}	20	10599
685	307.41	6	0	{"brand": "Gucci"}	20	10600
686	307.41	2	0	{"brand": "Gucci"}	20	10601
687	303.70	5	0	{"brand": "Uniqlo"}	21	10002
688	303.70	15	0	{"brand": "Uniqlo"}	21	10003
689	303.70	15	0	{"brand": "Uniqlo"}	21	10004
690	303.70	5	0	{"brand": "Uniqlo"}	21	10005
691	303.70	5	0	{"brand": "Uniqlo"}	21	10006
692	303.70	15	0	{"brand": "Uniqlo"}	21	10007
693	303.70	15	0	{"brand": "Uniqlo"}	21	10008
694	303.70	5	0	{"brand": "Uniqlo"}	21	10009
695	465.84	2	0	{"brand": "Uniqlo"}	21	10024
696	465.84	2	0	{"brand": "Uniqlo"}	21	10025
697	465.84	2	0	{"brand": "Uniqlo"}	21	10026
698	465.84	2	0	{"brand": "Uniqlo"}	21	10027
699	465.84	2	0	{"brand": "Uniqlo"}	21	10028
700	465.84	2	0	{"brand": "Uniqlo"}	21	10029
701	223.21	4	0	{"brand": "Uniqlo"}	21	10090
702	223.21	4	0	{"brand": "Uniqlo"}	21	10091
703	223.21	4	0	{"brand": "Uniqlo"}	21	10092
704	223.21	4	0	{"brand": "Uniqlo"}	21	10093
705	223.21	4	0	{"brand": "Uniqlo"}	21	10094
706	223.21	4	0	{"brand": "Uniqlo"}	21	10095
707	100.62	4	0	{"brand": "Uniqlo"}	21	10126
708	100.62	4	0	{"brand": "Uniqlo"}	21	10127
709	230.16	18	0	{"brand": "Uniqlo"}	21	10148
710	230.16	6	0	{"brand": "Uniqlo"}	21	10149
711	230.16	6	0	{"brand": "Uniqlo"}	21	10150
712	230.16	18	0	{"brand": "Uniqlo"}	21	10151
713	230.16	6	0	{"brand": "Uniqlo"}	21	10152
714	230.16	6	0	{"brand": "Uniqlo"}	21	10153
715	303.70	5	0	{"brand": "Uniqlo"}	22	10002
716	303.70	15	0	{"brand": "Uniqlo"}	22	10003
717	303.70	15	0	{"brand": "Uniqlo"}	22	10004
718	303.70	5	0	{"brand": "Uniqlo"}	22	10005
719	303.70	5	0	{"brand": "Uniqlo"}	22	10006
720	303.70	15	0	{"brand": "Uniqlo"}	22	10007
721	303.70	15	0	{"brand": "Uniqlo"}	22	10008
722	303.70	5	0	{"brand": "Uniqlo"}	22	10009
723	465.84	5	14	{"brand": "Uniqlo"}	22	10024
724	465.84	5	14	{"brand": "Uniqlo"}	22	10025
725	465.84	5	14	{"brand": "Uniqlo"}	22	10026
726	465.84	5	14	{"brand": "Uniqlo"}	22	10027
727	465.84	5	14	{"brand": "Uniqlo"}	22	10028
728	465.84	5	14	{"brand": "Uniqlo"}	22	10029
729	223.21	6	15	{"brand": "Uniqlo"}	22	10090
730	223.21	6	15	{"brand": "Uniqlo"}	22	10091
731	223.21	6	15	{"brand": "Uniqlo"}	22	10092
732	223.21	6	15	{"brand": "Uniqlo"}	22	10093
733	223.21	6	15	{"brand": "Uniqlo"}	22	10094
734	223.21	6	15	{"brand": "Uniqlo"}	22	10095
735	100.62	3	0	{"brand": "Uniqlo"}	22	10126
736	100.62	3	0	{"brand": "Uniqlo"}	22	10127
737	230.16	24	0	{"brand": "Uniqlo"}	22	10148
738	230.16	8	0	{"brand": "Uniqlo"}	22	10149
739	230.16	8	0	{"brand": "Uniqlo"}	22	10150
740	230.16	24	0	{"brand": "Uniqlo"}	22	10151
741	230.16	8	0	{"brand": "Uniqlo"}	22	10152
742	230.16	8	0	{"brand": "Uniqlo"}	22	10153
743	301.21	2	0	{"brand": "Zara"}	23	10250
744	301.21	2	0	{"brand": "Zara"}	23	10251
745	301.21	2	0	{"brand": "Zara"}	23	10252
746	301.21	2	0	{"brand": "Zara"}	23	10253
747	301.21	2	0	{"brand": "Zara"}	23	10254
748	301.21	2	0	{"brand": "Zara"}	23	10255
749	307.44	4	6	{"brand": "Zara"}	23	10360
750	307.44	4	6	{"brand": "Zara"}	23	10361
751	307.44	4	6	{"brand": "Zara"}	23	10362
752	307.44	4	6	{"brand": "Zara"}	23	10363
753	307.44	4	6	{"brand": "Zara"}	23	10364
754	307.44	4	6	{"brand": "Zara"}	23	10365
755	154.56	8	0	{"brand": "Zara"}	23	10396
756	154.56	8	0	{"brand": "Zara"}	23	10397
757	189.61	5	5	{"brand": "Zara"}	23	10480
758	189.61	5	5	{"brand": "Zara"}	23	10481
759	189.61	5	5	{"brand": "Zara"}	23	10482
760	189.61	5	5	{"brand": "Zara"}	23	10483
761	189.61	5	5	{"brand": "Zara"}	23	10484
762	189.61	5	5	{"brand": "Zara"}	23	10485
763	307.32	5	0	{"brand": "Zara"}	23	10502
764	307.32	15	0	{"brand": "Zara"}	23	10503
765	307.32	15	0	{"brand": "Zara"}	23	10504
766	307.32	5	0	{"brand": "Zara"}	23	10505
767	307.32	5	0	{"brand": "Zara"}	23	10506
768	307.32	15	0	{"brand": "Zara"}	23	10507
769	307.32	15	0	{"brand": "Zara"}	23	10508
770	307.32	5	0	{"brand": "Zara"}	23	10509
771	89.51	3	0	{"brand": "Nike"}	24	10082
772	89.51	9	0	{"brand": "Nike"}	24	10083
773	89.51	9	0	{"brand": "Nike"}	24	10084
774	89.51	3	0	{"brand": "Nike"}	24	10085
775	89.51	3	0	{"brand": "Nike"}	24	10086
776	89.51	9	0	{"brand": "Nike"}	24	10087
777	89.51	9	0	{"brand": "Nike"}	24	10088
778	89.51	3	0	{"brand": "Nike"}	24	10089
779	235.58	21	0	{"brand": "Nike"}	24	10154
780	235.58	7	0	{"brand": "Nike"}	24	10155
781	235.58	7	0	{"brand": "Nike"}	24	10156
782	235.58	21	0	{"brand": "Nike"}	24	10157
783	235.58	7	0	{"brand": "Nike"}	24	10158
784	235.58	7	0	{"brand": "Nike"}	24	10159
785	325.68	6	0	{"brand": "Nike"}	24	10168
786	325.68	18	0	{"brand": "Nike"}	24	10169
787	325.68	18	0	{"brand": "Nike"}	24	10170
788	325.68	6	0	{"brand": "Nike"}	24	10171
789	325.68	6	0	{"brand": "Nike"}	24	10172
790	325.68	18	0	{"brand": "Nike"}	24	10173
791	325.68	18	0	{"brand": "Nike"}	24	10174
792	325.68	6	0	{"brand": "Nike"}	24	10175
793	188.14	4	23	{"brand": "Nike"}	24	10228
794	188.14	12	23	{"brand": "Nike"}	24	10229
795	188.14	12	23	{"brand": "Nike"}	24	10230
796	188.14	4	23	{"brand": "Nike"}	24	10231
797	188.14	4	23	{"brand": "Nike"}	24	10232
798	188.14	12	23	{"brand": "Nike"}	24	10233
799	188.14	12	23	{"brand": "Nike"}	24	10234
800	188.14	4	23	{"brand": "Nike"}	24	10235
801	195.55	9	0	{"brand": "Nike"}	24	10330
802	195.55	3	0	{"brand": "Nike"}	24	10331
803	195.55	3	0	{"brand": "Nike"}	24	10332
804	195.55	9	0	{"brand": "Nike"}	24	10333
805	195.55	3	0	{"brand": "Nike"}	24	10334
806	195.55	3	0	{"brand": "Nike"}	24	10335
807	325.12	4	0	{"brand": "Gap"}	25	10018
808	325.12	4	0	{"brand": "Gap"}	25	10019
809	325.12	4	0	{"brand": "Gap"}	25	10020
810	325.12	4	0	{"brand": "Gap"}	25	10021
811	325.12	4	0	{"brand": "Gap"}	25	10022
812	325.12	4	0	{"brand": "Gap"}	25	10023
813	403.31	4	7	{"brand": "Gap"}	25	10074
814	403.31	12	7	{"brand": "Gap"}	25	10075
815	403.31	12	7	{"brand": "Gap"}	25	10076
816	403.31	4	7	{"brand": "Gap"}	25	10077
817	403.31	4	7	{"brand": "Gap"}	25	10078
818	403.31	12	7	{"brand": "Gap"}	25	10079
819	403.31	12	7	{"brand": "Gap"}	25	10080
820	403.31	4	7	{"brand": "Gap"}	25	10081
821	163.11	7	0	{"brand": "Gap"}	25	10134
822	163.11	21	0	{"brand": "Gap"}	25	10135
823	163.11	21	0	{"brand": "Gap"}	25	10136
824	163.11	7	0	{"brand": "Gap"}	25	10137
825	163.11	7	0	{"brand": "Gap"}	25	10138
826	163.11	21	0	{"brand": "Gap"}	25	10139
827	163.11	21	0	{"brand": "Gap"}	25	10140
828	163.11	7	0	{"brand": "Gap"}	25	10141
829	312.99	5	0	{"brand": "Gap"}	25	10310
830	312.99	5	0	{"brand": "Gap"}	25	10311
831	95.00	7	0	{"brand": "Gap"}	25	10414
832	95.00	7	0	{"brand": "Gap"}	25	10415
833	301.21	7	23	{"brand": "Zara"}	26	10250
834	301.21	7	23	{"brand": "Zara"}	26	10251
835	301.21	7	23	{"brand": "Zara"}	26	10252
836	301.21	7	23	{"brand": "Zara"}	26	10253
837	301.21	7	23	{"brand": "Zara"}	26	10254
838	301.21	7	23	{"brand": "Zara"}	26	10255
839	307.44	4	7	{"brand": "Zara"}	26	10360
840	307.44	4	7	{"brand": "Zara"}	26	10361
841	307.44	4	7	{"brand": "Zara"}	26	10362
842	307.44	4	7	{"brand": "Zara"}	26	10363
843	307.44	4	7	{"brand": "Zara"}	26	10364
844	307.44	4	7	{"brand": "Zara"}	26	10365
845	154.56	4	0	{"brand": "Zara"}	26	10396
846	154.56	4	0	{"brand": "Zara"}	26	10397
847	189.61	7	0	{"brand": "Zara"}	26	10480
848	189.61	7	0	{"brand": "Zara"}	26	10481
849	189.61	7	0	{"brand": "Zara"}	26	10482
850	189.61	7	0	{"brand": "Zara"}	26	10483
851	189.61	7	0	{"brand": "Zara"}	26	10484
852	189.61	7	0	{"brand": "Zara"}	26	10485
853	307.32	2	30	{"brand": "Zara"}	26	10502
854	307.32	6	30	{"brand": "Zara"}	26	10503
855	307.32	6	30	{"brand": "Zara"}	26	10504
856	307.32	2	30	{"brand": "Zara"}	26	10505
857	307.32	2	30	{"brand": "Zara"}	26	10506
858	307.32	6	30	{"brand": "Zara"}	26	10507
859	307.32	6	30	{"brand": "Zara"}	26	10508
860	307.32	2	30	{"brand": "Zara"}	26	10509
861	151.67	3	0	{"brand": "Levi s"}	27	10000
862	151.67	3	0	{"brand": "Levi s"}	27	10001
863	198.17	5	0	{"brand": "Levi s"}	27	10060
864	198.17	15	0	{"brand": "Levi s"}	27	10061
865	198.17	15	0	{"brand": "Levi s"}	27	10062
866	198.17	5	0	{"brand": "Levi s"}	27	10063
867	198.17	5	0	{"brand": "Levi s"}	27	10064
868	198.17	15	0	{"brand": "Levi s"}	27	10065
869	198.17	15	0	{"brand": "Levi s"}	27	10066
870	198.17	5	0	{"brand": "Levi s"}	27	10067
871	245.64	4	12	{"brand": "Levi s"}	27	10096
872	245.64	12	12	{"brand": "Levi s"}	27	10097
873	245.64	12	12	{"brand": "Levi s"}	27	10098
874	245.64	4	12	{"brand": "Levi s"}	27	10099
875	245.64	4	12	{"brand": "Levi s"}	27	10100
876	245.64	12	12	{"brand": "Levi s"}	27	10101
877	245.64	12	12	{"brand": "Levi s"}	27	10102
878	245.64	4	12	{"brand": "Levi s"}	27	10103
879	154.98	6	33	{"brand": "Levi s"}	27	10104
880	154.98	18	33	{"brand": "Levi s"}	27	10105
881	154.98	18	33	{"brand": "Levi s"}	27	10106
882	154.98	6	33	{"brand": "Levi s"}	27	10107
883	154.98	6	33	{"brand": "Levi s"}	27	10108
884	154.98	18	33	{"brand": "Levi s"}	27	10109
885	154.98	18	33	{"brand": "Levi s"}	27	10110
886	154.98	6	33	{"brand": "Levi s"}	27	10111
887	149.69	3	6	{"brand": "Levi s"}	27	10128
888	149.69	3	6	{"brand": "Levi s"}	27	10129
889	149.69	3	6	{"brand": "Levi s"}	27	10130
890	149.69	3	6	{"brand": "Levi s"}	27	10131
891	149.69	3	6	{"brand": "Levi s"}	27	10132
892	149.69	3	6	{"brand": "Levi s"}	27	10133
893	151.67	3	0	{"brand": "Levi s"}	28	10000
894	151.67	3	0	{"brand": "Levi s"}	28	10001
895	198.17	8	0	{"brand": "Levi s"}	28	10060
896	198.17	24	0	{"brand": "Levi s"}	28	10061
897	198.17	24	0	{"brand": "Levi s"}	28	10062
898	198.17	8	0	{"brand": "Levi s"}	28	10063
899	198.17	8	0	{"brand": "Levi s"}	28	10064
900	198.17	24	0	{"brand": "Levi s"}	28	10065
901	198.17	24	0	{"brand": "Levi s"}	28	10066
902	198.17	8	0	{"brand": "Levi s"}	28	10067
903	245.64	2	0	{"brand": "Levi s"}	28	10096
904	245.64	6	0	{"brand": "Levi s"}	28	10097
905	245.64	6	0	{"brand": "Levi s"}	28	10098
906	245.64	2	0	{"brand": "Levi s"}	28	10099
907	245.64	2	0	{"brand": "Levi s"}	28	10100
908	245.64	6	0	{"brand": "Levi s"}	28	10101
909	245.64	6	0	{"brand": "Levi s"}	28	10102
910	245.64	2	0	{"brand": "Levi s"}	28	10103
911	154.98	4	0	{"brand": "Levi s"}	28	10104
912	154.98	12	0	{"brand": "Levi s"}	28	10105
913	154.98	12	0	{"brand": "Levi s"}	28	10106
914	154.98	4	0	{"brand": "Levi s"}	28	10107
915	154.98	4	0	{"brand": "Levi s"}	28	10108
916	154.98	12	0	{"brand": "Levi s"}	28	10109
917	154.98	12	0	{"brand": "Levi s"}	28	10110
918	154.98	4	0	{"brand": "Levi s"}	28	10111
919	149.69	4	0	{"brand": "Levi s"}	28	10128
920	149.69	4	0	{"brand": "Levi s"}	28	10129
921	149.69	4	0	{"brand": "Levi s"}	28	10130
922	149.69	4	0	{"brand": "Levi s"}	28	10131
923	149.69	4	0	{"brand": "Levi s"}	28	10132
924	149.69	4	0	{"brand": "Levi s"}	28	10133
925	69.51	6	0	{"brand": "H&M"}	29	10010
926	69.51	18	0	{"brand": "H&M"}	29	10011
927	69.51	18	0	{"brand": "H&M"}	29	10012
928	69.51	6	0	{"brand": "H&M"}	29	10013
929	69.51	6	0	{"brand": "H&M"}	29	10014
930	69.51	18	0	{"brand": "H&M"}	29	10015
931	69.51	18	0	{"brand": "H&M"}	29	10016
932	69.51	6	0	{"brand": "H&M"}	29	10017
933	458.84	7	0	{"brand": "H&M"}	29	10046
934	458.84	7	0	{"brand": "H&M"}	29	10047
935	458.84	7	0	{"brand": "H&M"}	29	10048
936	458.84	7	0	{"brand": "H&M"}	29	10049
937	458.84	7	0	{"brand": "H&M"}	29	10050
938	458.84	7	0	{"brand": "H&M"}	29	10051
939	341.49	2	0	{"brand": "H&M"}	29	10118
940	341.49	6	0	{"brand": "H&M"}	29	10119
941	341.49	6	0	{"brand": "H&M"}	29	10120
942	341.49	2	0	{"brand": "H&M"}	29	10121
943	341.49	2	0	{"brand": "H&M"}	29	10122
944	341.49	6	0	{"brand": "H&M"}	29	10123
945	341.49	6	0	{"brand": "H&M"}	29	10124
946	341.49	2	0	{"brand": "H&M"}	29	10125
947	62.10	4	0	{"brand": "H&M"}	29	10142
948	62.10	4	0	{"brand": "H&M"}	29	10143
949	62.10	4	0	{"brand": "H&M"}	29	10144
950	62.10	4	0	{"brand": "H&M"}	29	10145
951	62.10	4	0	{"brand": "H&M"}	29	10146
952	62.10	4	0	{"brand": "H&M"}	29	10147
953	338.07	7	0	{"brand": "H&M"}	29	10206
954	338.07	21	0	{"brand": "H&M"}	29	10207
955	338.07	21	0	{"brand": "H&M"}	29	10208
956	338.07	7	0	{"brand": "H&M"}	29	10209
957	338.07	7	0	{"brand": "H&M"}	29	10210
958	338.07	21	0	{"brand": "H&M"}	29	10211
959	338.07	21	0	{"brand": "H&M"}	29	10212
960	338.07	7	0	{"brand": "H&M"}	29	10213
961	303.70	8	0	{"brand": "Uniqlo"}	30	10002
962	303.70	24	0	{"brand": "Uniqlo"}	30	10003
963	303.70	24	0	{"brand": "Uniqlo"}	30	10004
964	303.70	8	0	{"brand": "Uniqlo"}	30	10005
965	303.70	8	0	{"brand": "Uniqlo"}	30	10006
966	303.70	24	0	{"brand": "Uniqlo"}	30	10007
967	303.70	24	0	{"brand": "Uniqlo"}	30	10008
968	303.70	8	0	{"brand": "Uniqlo"}	30	10009
969	465.84	7	0	{"brand": "Uniqlo"}	30	10024
970	465.84	7	0	{"brand": "Uniqlo"}	30	10025
971	465.84	7	0	{"brand": "Uniqlo"}	30	10026
972	465.84	7	0	{"brand": "Uniqlo"}	30	10027
973	465.84	7	0	{"brand": "Uniqlo"}	30	10028
974	465.84	7	0	{"brand": "Uniqlo"}	30	10029
975	223.21	5	5	{"brand": "Uniqlo"}	30	10090
976	223.21	5	5	{"brand": "Uniqlo"}	30	10091
977	223.21	5	5	{"brand": "Uniqlo"}	30	10092
978	223.21	5	5	{"brand": "Uniqlo"}	30	10093
979	223.21	5	5	{"brand": "Uniqlo"}	30	10094
980	223.21	5	5	{"brand": "Uniqlo"}	30	10095
981	100.62	2	0	{"brand": "Uniqlo"}	30	10126
982	100.62	2	0	{"brand": "Uniqlo"}	30	10127
983	230.16	12	0	{"brand": "Uniqlo"}	30	10148
984	230.16	4	0	{"brand": "Uniqlo"}	30	10149
985	230.16	4	0	{"brand": "Uniqlo"}	30	10150
986	230.16	12	0	{"brand": "Uniqlo"}	30	10151
987	230.16	4	0	{"brand": "Uniqlo"}	30	10152
988	230.16	4	0	{"brand": "Uniqlo"}	30	10153
989	301.21	4	6	{"brand": "Zara"}	31	10250
990	301.21	4	6	{"brand": "Zara"}	31	10251
991	301.21	4	6	{"brand": "Zara"}	31	10252
992	301.21	4	6	{"brand": "Zara"}	31	10253
993	301.21	4	6	{"brand": "Zara"}	31	10254
994	301.21	4	6	{"brand": "Zara"}	31	10255
995	307.44	5	0	{"brand": "Zara"}	31	10360
996	307.44	5	0	{"brand": "Zara"}	31	10361
997	307.44	5	0	{"brand": "Zara"}	31	10362
998	307.44	5	0	{"brand": "Zara"}	31	10363
999	307.44	5	0	{"brand": "Zara"}	31	10364
1000	307.44	5	0	{"brand": "Zara"}	31	10365
1001	154.56	6	0	{"brand": "Zara"}	31	10396
1002	154.56	6	0	{"brand": "Zara"}	31	10397
1003	189.61	8	0	{"brand": "Zara"}	31	10480
1004	189.61	8	0	{"brand": "Zara"}	31	10481
1005	189.61	8	0	{"brand": "Zara"}	31	10482
1006	189.61	8	0	{"brand": "Zara"}	31	10483
1007	189.61	8	0	{"brand": "Zara"}	31	10484
1008	189.61	8	0	{"brand": "Zara"}	31	10485
1009	307.32	3	0	{"brand": "Zara"}	31	10502
1010	307.32	9	0	{"brand": "Zara"}	31	10503
1011	307.32	9	0	{"brand": "Zara"}	31	10504
1012	307.32	3	0	{"brand": "Zara"}	31	10505
1013	307.32	3	0	{"brand": "Zara"}	31	10506
1014	307.32	9	0	{"brand": "Zara"}	31	10507
1015	307.32	9	0	{"brand": "Zara"}	31	10508
1016	307.32	3	0	{"brand": "Zara"}	31	10509
1017	303.70	7	0	{"brand": "Uniqlo"}	32	10002
1018	303.70	21	0	{"brand": "Uniqlo"}	32	10003
1019	303.70	21	0	{"brand": "Uniqlo"}	32	10004
1020	303.70	7	0	{"brand": "Uniqlo"}	32	10005
1021	303.70	7	0	{"brand": "Uniqlo"}	32	10006
1022	303.70	21	0	{"brand": "Uniqlo"}	32	10007
1023	303.70	21	0	{"brand": "Uniqlo"}	32	10008
1024	303.70	7	0	{"brand": "Uniqlo"}	32	10009
1025	465.84	8	0	{"brand": "Uniqlo"}	32	10024
1026	465.84	8	0	{"brand": "Uniqlo"}	32	10025
1027	465.84	8	0	{"brand": "Uniqlo"}	32	10026
1028	465.84	8	0	{"brand": "Uniqlo"}	32	10027
1029	465.84	8	0	{"brand": "Uniqlo"}	32	10028
1030	465.84	8	0	{"brand": "Uniqlo"}	32	10029
1031	223.21	2	0	{"brand": "Uniqlo"}	32	10090
1032	223.21	2	0	{"brand": "Uniqlo"}	32	10091
1033	223.21	2	0	{"brand": "Uniqlo"}	32	10092
1034	223.21	2	0	{"brand": "Uniqlo"}	32	10093
1035	223.21	2	0	{"brand": "Uniqlo"}	32	10094
1036	223.21	2	0	{"brand": "Uniqlo"}	32	10095
1037	100.62	5	0	{"brand": "Uniqlo"}	32	10126
1038	100.62	5	0	{"brand": "Uniqlo"}	32	10127
1039	230.16	12	0	{"brand": "Uniqlo"}	32	10148
1040	230.16	4	0	{"brand": "Uniqlo"}	32	10149
1041	230.16	4	0	{"brand": "Uniqlo"}	32	10150
1042	230.16	12	0	{"brand": "Uniqlo"}	32	10151
1043	230.16	4	0	{"brand": "Uniqlo"}	32	10152
1044	230.16	4	0	{"brand": "Uniqlo"}	32	10153
1045	444.22	6	0	{"brand": "Prada"}	33	10030
1046	444.22	18	0	{"brand": "Prada"}	33	10031
1047	444.22	18	0	{"brand": "Prada"}	33	10032
1048	444.22	6	0	{"brand": "Prada"}	33	10033
1049	444.22	6	0	{"brand": "Prada"}	33	10034
1050	444.22	18	0	{"brand": "Prada"}	33	10035
1051	444.22	18	0	{"brand": "Prada"}	33	10036
1052	444.22	6	0	{"brand": "Prada"}	33	10037
1053	298.12	8	0	{"brand": "Prada"}	33	10184
1054	298.12	24	0	{"brand": "Prada"}	33	10185
1055	298.12	24	0	{"brand": "Prada"}	33	10186
1056	298.12	8	0	{"brand": "Prada"}	33	10187
1057	298.12	8	0	{"brand": "Prada"}	33	10188
1058	298.12	24	0	{"brand": "Prada"}	33	10189
1059	298.12	24	0	{"brand": "Prada"}	33	10190
1060	298.12	8	0	{"brand": "Prada"}	33	10191
1061	433.68	5	0	{"brand": "Prada"}	33	10214
1062	433.68	5	0	{"brand": "Prada"}	33	10215
1063	433.68	5	0	{"brand": "Prada"}	33	10216
1064	433.68	5	0	{"brand": "Prada"}	33	10217
1065	433.68	5	0	{"brand": "Prada"}	33	10218
1066	433.68	5	0	{"brand": "Prada"}	33	10219
1067	275.97	5	0	{"brand": "Prada"}	33	10256
1068	275.97	15	0	{"brand": "Prada"}	33	10257
1069	275.97	15	0	{"brand": "Prada"}	33	10258
1070	275.97	5	0	{"brand": "Prada"}	33	10259
1071	275.97	5	0	{"brand": "Prada"}	33	10260
1072	275.97	15	0	{"brand": "Prada"}	33	10261
1073	275.97	15	0	{"brand": "Prada"}	33	10262
1074	275.97	5	0	{"brand": "Prada"}	33	10263
1075	423.33	7	0	{"brand": "Prada"}	33	10272
1076	423.33	21	0	{"brand": "Prada"}	33	10273
1077	423.33	21	0	{"brand": "Prada"}	33	10274
1078	423.33	7	0	{"brand": "Prada"}	33	10275
1079	423.33	7	0	{"brand": "Prada"}	33	10276
1080	423.33	21	0	{"brand": "Prada"}	33	10277
1081	423.33	21	0	{"brand": "Prada"}	33	10278
1082	423.33	7	0	{"brand": "Prada"}	33	10279
1083	69.51	6	0	{"brand": "H&M"}	34	10010
1084	69.51	18	0	{"brand": "H&M"}	34	10011
1085	69.51	18	0	{"brand": "H&M"}	34	10012
1086	69.51	6	0	{"brand": "H&M"}	34	10013
1087	69.51	6	0	{"brand": "H&M"}	34	10014
1088	69.51	18	0	{"brand": "H&M"}	34	10015
1089	69.51	18	0	{"brand": "H&M"}	34	10016
1090	69.51	6	0	{"brand": "H&M"}	34	10017
1091	458.84	6	0	{"brand": "H&M"}	34	10046
1092	458.84	6	0	{"brand": "H&M"}	34	10047
1093	458.84	6	0	{"brand": "H&M"}	34	10048
1094	458.84	6	0	{"brand": "H&M"}	34	10049
1095	458.84	6	0	{"brand": "H&M"}	34	10050
1096	458.84	6	0	{"brand": "H&M"}	34	10051
1097	341.49	6	0	{"brand": "H&M"}	34	10118
1098	341.49	18	0	{"brand": "H&M"}	34	10119
1099	341.49	18	0	{"brand": "H&M"}	34	10120
1100	341.49	6	0	{"brand": "H&M"}	34	10121
1101	341.49	6	0	{"brand": "H&M"}	34	10122
1102	341.49	18	0	{"brand": "H&M"}	34	10123
1103	341.49	18	0	{"brand": "H&M"}	34	10124
1104	341.49	6	0	{"brand": "H&M"}	34	10125
1105	62.10	5	0	{"brand": "H&M"}	34	10142
1106	62.10	5	0	{"brand": "H&M"}	34	10143
1107	62.10	5	0	{"brand": "H&M"}	34	10144
1108	62.10	5	0	{"brand": "H&M"}	34	10145
1109	62.10	5	0	{"brand": "H&M"}	34	10146
1110	62.10	5	0	{"brand": "H&M"}	34	10147
1111	338.07	3	0	{"brand": "H&M"}	34	10206
1112	338.07	9	0	{"brand": "H&M"}	34	10207
1113	338.07	9	0	{"brand": "H&M"}	34	10208
1114	338.07	3	0	{"brand": "H&M"}	34	10209
1115	338.07	3	0	{"brand": "H&M"}	34	10210
1116	338.07	9	0	{"brand": "H&M"}	34	10211
1117	338.07	9	0	{"brand": "H&M"}	34	10212
1118	338.07	3	0	{"brand": "H&M"}	34	10213
1119	325.12	3	12	{"brand": "Gap"}	35	10018
1120	325.12	3	12	{"brand": "Gap"}	35	10019
1121	325.12	3	12	{"brand": "Gap"}	35	10020
1122	325.12	3	12	{"brand": "Gap"}	35	10021
1123	325.12	3	12	{"brand": "Gap"}	35	10022
1124	325.12	3	12	{"brand": "Gap"}	35	10023
1125	403.31	3	0	{"brand": "Gap"}	35	10074
1126	403.31	9	0	{"brand": "Gap"}	35	10075
1127	403.31	9	0	{"brand": "Gap"}	35	10076
1128	403.31	3	0	{"brand": "Gap"}	35	10077
1129	403.31	3	0	{"brand": "Gap"}	35	10078
1130	403.31	9	0	{"brand": "Gap"}	35	10079
1131	403.31	9	0	{"brand": "Gap"}	35	10080
1132	403.31	3	0	{"brand": "Gap"}	35	10081
1133	163.11	6	7	{"brand": "Gap"}	35	10134
1134	163.11	18	7	{"brand": "Gap"}	35	10135
1135	163.11	18	7	{"brand": "Gap"}	35	10136
1136	163.11	6	7	{"brand": "Gap"}	35	10137
1137	163.11	6	7	{"brand": "Gap"}	35	10138
1138	163.11	18	7	{"brand": "Gap"}	35	10139
1139	163.11	18	7	{"brand": "Gap"}	35	10140
1140	163.11	6	7	{"brand": "Gap"}	35	10141
1141	312.99	7	0	{"brand": "Gap"}	35	10310
1142	312.99	7	0	{"brand": "Gap"}	35	10311
1143	95.00	3	0	{"brand": "Gap"}	35	10414
1144	95.00	3	0	{"brand": "Gap"}	35	10415
1145	89.51	4	0	{"brand": "Nike"}	36	10082
1146	89.51	12	0	{"brand": "Nike"}	36	10083
1147	89.51	12	0	{"brand": "Nike"}	36	10084
1148	89.51	4	0	{"brand": "Nike"}	36	10085
1149	89.51	4	0	{"brand": "Nike"}	36	10086
1150	89.51	12	0	{"brand": "Nike"}	36	10087
1151	89.51	12	0	{"brand": "Nike"}	36	10088
1152	89.51	4	0	{"brand": "Nike"}	36	10089
1153	235.58	9	0	{"brand": "Nike"}	36	10154
1154	235.58	3	0	{"brand": "Nike"}	36	10155
1155	235.58	3	0	{"brand": "Nike"}	36	10156
1156	235.58	9	0	{"brand": "Nike"}	36	10157
1157	235.58	3	0	{"brand": "Nike"}	36	10158
1158	235.58	3	0	{"brand": "Nike"}	36	10159
1159	325.68	4	0	{"brand": "Nike"}	36	10168
1160	325.68	12	0	{"brand": "Nike"}	36	10169
1161	325.68	12	0	{"brand": "Nike"}	36	10170
1162	325.68	4	0	{"brand": "Nike"}	36	10171
1163	325.68	4	0	{"brand": "Nike"}	36	10172
1164	325.68	12	0	{"brand": "Nike"}	36	10173
1165	325.68	12	0	{"brand": "Nike"}	36	10174
1166	325.68	4	0	{"brand": "Nike"}	36	10175
1167	188.14	8	12	{"brand": "Nike"}	36	10228
1168	188.14	24	12	{"brand": "Nike"}	36	10229
1169	188.14	24	12	{"brand": "Nike"}	36	10230
1170	188.14	8	12	{"brand": "Nike"}	36	10231
1171	188.14	8	12	{"brand": "Nike"}	36	10232
1172	188.14	24	12	{"brand": "Nike"}	36	10233
1173	188.14	24	12	{"brand": "Nike"}	36	10234
1174	188.14	8	12	{"brand": "Nike"}	36	10235
1175	195.55	15	0	{"brand": "Nike"}	36	10330
1176	195.55	5	0	{"brand": "Nike"}	36	10331
1177	195.55	5	0	{"brand": "Nike"}	36	10332
1178	195.55	15	0	{"brand": "Nike"}	36	10333
1179	195.55	5	0	{"brand": "Nike"}	36	10334
1180	195.55	5	0	{"brand": "Nike"}	36	10335
1181	325.12	8	0	{"brand": "Gap"}	37	10018
1182	325.12	8	0	{"brand": "Gap"}	37	10019
1183	325.12	8	0	{"brand": "Gap"}	37	10020
1184	325.12	8	0	{"brand": "Gap"}	37	10021
1185	325.12	8	0	{"brand": "Gap"}	37	10022
1186	325.12	8	0	{"brand": "Gap"}	37	10023
1187	403.31	5	0	{"brand": "Gap"}	37	10074
1188	403.31	15	0	{"brand": "Gap"}	37	10075
1189	403.31	15	0	{"brand": "Gap"}	37	10076
1190	403.31	5	0	{"brand": "Gap"}	37	10077
1191	403.31	5	0	{"brand": "Gap"}	37	10078
1192	403.31	15	0	{"brand": "Gap"}	37	10079
1193	403.31	15	0	{"brand": "Gap"}	37	10080
1194	403.31	5	0	{"brand": "Gap"}	37	10081
1195	163.11	8	0	{"brand": "Gap"}	37	10134
1196	163.11	24	0	{"brand": "Gap"}	37	10135
1197	163.11	24	0	{"brand": "Gap"}	37	10136
1198	163.11	8	0	{"brand": "Gap"}	37	10137
1199	163.11	8	0	{"brand": "Gap"}	37	10138
1200	163.11	24	0	{"brand": "Gap"}	37	10139
1201	163.11	24	0	{"brand": "Gap"}	37	10140
1202	163.11	8	0	{"brand": "Gap"}	37	10141
1203	312.99	8	0	{"brand": "Gap"}	37	10310
1204	312.99	8	0	{"brand": "Gap"}	37	10311
1205	95.00	8	20	{"brand": "Gap"}	37	10414
1206	95.00	8	20	{"brand": "Gap"}	37	10415
1207	292.99	4	11	{"brand": "Adidas"}	38	10068
1208	292.99	4	11	{"brand": "Adidas"}	38	10069
1209	292.99	4	11	{"brand": "Adidas"}	38	10070
1210	292.99	4	11	{"brand": "Adidas"}	38	10071
1211	292.99	4	11	{"brand": "Adidas"}	38	10072
1212	292.99	4	11	{"brand": "Adidas"}	38	10073
1213	431.66	8	0	{"brand": "Adidas"}	38	10112
1214	431.66	8	0	{"brand": "Adidas"}	38	10113
1215	431.66	8	0	{"brand": "Adidas"}	38	10114
1216	431.66	8	0	{"brand": "Adidas"}	38	10115
1217	431.66	8	0	{"brand": "Adidas"}	38	10116
1218	431.66	8	0	{"brand": "Adidas"}	38	10117
1219	405.32	6	0	{"brand": "Adidas"}	38	10160
1220	405.32	18	0	{"brand": "Adidas"}	38	10161
1221	405.32	18	0	{"brand": "Adidas"}	38	10162
1222	405.32	6	0	{"brand": "Adidas"}	38	10163
1223	405.32	6	0	{"brand": "Adidas"}	38	10164
1224	405.32	18	0	{"brand": "Adidas"}	38	10165
1225	405.32	18	0	{"brand": "Adidas"}	38	10166
1226	405.32	6	0	{"brand": "Adidas"}	38	10167
1227	276.94	3	12	{"brand": "Adidas"}	38	10286
1228	276.94	9	12	{"brand": "Adidas"}	38	10287
1229	276.94	9	12	{"brand": "Adidas"}	38	10288
1230	276.94	3	12	{"brand": "Adidas"}	38	10289
1231	276.94	3	12	{"brand": "Adidas"}	38	10290
1232	276.94	9	12	{"brand": "Adidas"}	38	10291
1233	276.94	9	12	{"brand": "Adidas"}	38	10292
1234	276.94	3	12	{"brand": "Adidas"}	38	10293
1235	298.66	6	0	{"brand": "Adidas"}	38	10294
1236	298.66	18	0	{"brand": "Adidas"}	38	10295
1237	298.66	18	0	{"brand": "Adidas"}	38	10296
1238	298.66	6	0	{"brand": "Adidas"}	38	10297
1239	298.66	6	0	{"brand": "Adidas"}	38	10298
1240	298.66	18	0	{"brand": "Adidas"}	38	10299
1241	298.66	18	0	{"brand": "Adidas"}	38	10300
1242	298.66	6	0	{"brand": "Adidas"}	38	10301
1243	292.99	5	0	{"brand": "Adidas"}	39	10068
1244	292.99	5	0	{"brand": "Adidas"}	39	10069
1245	292.99	5	0	{"brand": "Adidas"}	39	10070
1246	292.99	5	0	{"brand": "Adidas"}	39	10071
1247	292.99	5	0	{"brand": "Adidas"}	39	10072
1248	292.99	5	0	{"brand": "Adidas"}	39	10073
1249	431.66	4	5	{"brand": "Adidas"}	39	10112
1250	431.66	4	5	{"brand": "Adidas"}	39	10113
1251	431.66	4	5	{"brand": "Adidas"}	39	10114
1252	431.66	4	5	{"brand": "Adidas"}	39	10115
1253	431.66	4	5	{"brand": "Adidas"}	39	10116
1254	431.66	4	5	{"brand": "Adidas"}	39	10117
1255	405.32	5	0	{"brand": "Adidas"}	39	10160
1256	405.32	15	0	{"brand": "Adidas"}	39	10161
1257	405.32	15	0	{"brand": "Adidas"}	39	10162
1258	405.32	5	0	{"brand": "Adidas"}	39	10163
1259	405.32	5	0	{"brand": "Adidas"}	39	10164
1260	405.32	15	0	{"brand": "Adidas"}	39	10165
1261	405.32	15	0	{"brand": "Adidas"}	39	10166
1262	405.32	5	0	{"brand": "Adidas"}	39	10167
1263	276.94	2	0	{"brand": "Adidas"}	39	10286
1264	276.94	6	0	{"brand": "Adidas"}	39	10287
1265	276.94	6	0	{"brand": "Adidas"}	39	10288
1266	276.94	2	0	{"brand": "Adidas"}	39	10289
1267	276.94	2	0	{"brand": "Adidas"}	39	10290
1268	276.94	6	0	{"brand": "Adidas"}	39	10291
1269	276.94	6	0	{"brand": "Adidas"}	39	10292
1270	276.94	2	0	{"brand": "Adidas"}	39	10293
1271	298.66	4	0	{"brand": "Adidas"}	39	10294
1272	298.66	12	0	{"brand": "Adidas"}	39	10295
1273	298.66	12	0	{"brand": "Adidas"}	39	10296
1274	298.66	4	0	{"brand": "Adidas"}	39	10297
1275	298.66	4	0	{"brand": "Adidas"}	39	10298
1276	298.66	12	0	{"brand": "Adidas"}	39	10299
1277	298.66	12	0	{"brand": "Adidas"}	39	10300
1278	298.66	4	0	{"brand": "Adidas"}	39	10301
1279	301.21	8	0	{"brand": "Zara"}	40	10250
1280	301.21	8	0	{"brand": "Zara"}	40	10251
1281	301.21	8	0	{"brand": "Zara"}	40	10252
1282	301.21	8	0	{"brand": "Zara"}	40	10253
1283	301.21	8	0	{"brand": "Zara"}	40	10254
1284	301.21	8	0	{"brand": "Zara"}	40	10255
1285	307.44	2	8	{"brand": "Zara"}	40	10360
1286	307.44	2	8	{"brand": "Zara"}	40	10361
1287	307.44	2	8	{"brand": "Zara"}	40	10362
1288	307.44	2	8	{"brand": "Zara"}	40	10363
1289	307.44	2	8	{"brand": "Zara"}	40	10364
1290	307.44	2	8	{"brand": "Zara"}	40	10365
1291	154.56	5	0	{"brand": "Zara"}	40	10396
1292	154.56	5	0	{"brand": "Zara"}	40	10397
1293	189.61	3	0	{"brand": "Zara"}	40	10480
1294	189.61	3	0	{"brand": "Zara"}	40	10481
1295	189.61	3	0	{"brand": "Zara"}	40	10482
1296	189.61	3	0	{"brand": "Zara"}	40	10483
1297	189.61	3	0	{"brand": "Zara"}	40	10484
1298	189.61	3	0	{"brand": "Zara"}	40	10485
1299	307.32	3	0	{"brand": "Zara"}	40	10502
1300	307.32	9	0	{"brand": "Zara"}	40	10503
1301	307.32	9	0	{"brand": "Zara"}	40	10504
1302	307.32	3	0	{"brand": "Zara"}	40	10505
1303	307.32	3	0	{"brand": "Zara"}	40	10506
1304	307.32	9	0	{"brand": "Zara"}	40	10507
1305	307.32	9	0	{"brand": "Zara"}	40	10508
1306	307.32	3	0	{"brand": "Zara"}	40	10509
1307	89.51	5	0	{"brand": "Nike"}	41	10082
1308	89.51	15	0	{"brand": "Nike"}	41	10083
1309	89.51	15	0	{"brand": "Nike"}	41	10084
1310	89.51	5	0	{"brand": "Nike"}	41	10085
1311	89.51	5	0	{"brand": "Nike"}	41	10086
1312	89.51	15	0	{"brand": "Nike"}	41	10087
1313	89.51	15	0	{"brand": "Nike"}	41	10088
1314	89.51	5	0	{"brand": "Nike"}	41	10089
1315	235.58	21	0	{"brand": "Nike"}	41	10154
1316	235.58	7	0	{"brand": "Nike"}	41	10155
1317	235.58	7	0	{"brand": "Nike"}	41	10156
1318	235.58	21	0	{"brand": "Nike"}	41	10157
1319	235.58	7	0	{"brand": "Nike"}	41	10158
1320	235.58	7	0	{"brand": "Nike"}	41	10159
1321	325.68	3	0	{"brand": "Nike"}	41	10168
1322	325.68	9	0	{"brand": "Nike"}	41	10169
1323	325.68	9	0	{"brand": "Nike"}	41	10170
1324	325.68	3	0	{"brand": "Nike"}	41	10171
1325	325.68	3	0	{"brand": "Nike"}	41	10172
1326	325.68	9	0	{"brand": "Nike"}	41	10173
1327	325.68	9	0	{"brand": "Nike"}	41	10174
1328	325.68	3	0	{"brand": "Nike"}	41	10175
1329	188.14	6	0	{"brand": "Nike"}	41	10228
1330	188.14	18	0	{"brand": "Nike"}	41	10229
1331	188.14	18	0	{"brand": "Nike"}	41	10230
1332	188.14	6	0	{"brand": "Nike"}	41	10231
1333	188.14	6	0	{"brand": "Nike"}	41	10232
1334	188.14	18	0	{"brand": "Nike"}	41	10233
1335	188.14	18	0	{"brand": "Nike"}	41	10234
1336	188.14	6	0	{"brand": "Nike"}	41	10235
1337	195.55	6	0	{"brand": "Nike"}	41	10330
1338	195.55	2	0	{"brand": "Nike"}	41	10331
1339	195.55	2	0	{"brand": "Nike"}	41	10332
1340	195.55	6	0	{"brand": "Nike"}	41	10333
1341	195.55	2	0	{"brand": "Nike"}	41	10334
1342	195.55	2	0	{"brand": "Nike"}	41	10335
1343	301.21	8	0	{"brand": "Zara"}	42	10250
1344	301.21	8	0	{"brand": "Zara"}	42	10251
1345	301.21	8	0	{"brand": "Zara"}	42	10252
1346	301.21	8	0	{"brand": "Zara"}	42	10253
1347	301.21	8	0	{"brand": "Zara"}	42	10254
1348	301.21	8	0	{"brand": "Zara"}	42	10255
1349	307.44	8	0	{"brand": "Zara"}	42	10360
1350	307.44	8	0	{"brand": "Zara"}	42	10361
1351	307.44	8	0	{"brand": "Zara"}	42	10362
1352	307.44	8	0	{"brand": "Zara"}	42	10363
1353	307.44	8	0	{"brand": "Zara"}	42	10364
1354	307.44	8	0	{"brand": "Zara"}	42	10365
1355	154.56	6	0	{"brand": "Zara"}	42	10396
1356	154.56	6	0	{"brand": "Zara"}	42	10397
1357	189.61	5	0	{"brand": "Zara"}	42	10480
1358	189.61	5	0	{"brand": "Zara"}	42	10481
1359	189.61	5	0	{"brand": "Zara"}	42	10482
1360	189.61	5	0	{"brand": "Zara"}	42	10483
1361	189.61	5	0	{"brand": "Zara"}	42	10484
1362	189.61	5	0	{"brand": "Zara"}	42	10485
1363	307.32	6	0	{"brand": "Zara"}	42	10502
1364	307.32	18	0	{"brand": "Zara"}	42	10503
1365	307.32	18	0	{"brand": "Zara"}	42	10504
1366	307.32	6	0	{"brand": "Zara"}	42	10505
1367	307.32	6	0	{"brand": "Zara"}	42	10506
1368	307.32	18	0	{"brand": "Zara"}	42	10507
1369	307.32	18	0	{"brand": "Zara"}	42	10508
1370	307.32	6	0	{"brand": "Zara"}	42	10509
1371	89.51	5	0	{"brand": "Nike"}	43	10082
1372	89.51	15	0	{"brand": "Nike"}	43	10083
1373	89.51	15	0	{"brand": "Nike"}	43	10084
1374	89.51	5	0	{"brand": "Nike"}	43	10085
1375	89.51	5	0	{"brand": "Nike"}	43	10086
1376	89.51	15	0	{"brand": "Nike"}	43	10087
1377	89.51	15	0	{"brand": "Nike"}	43	10088
1378	89.51	5	0	{"brand": "Nike"}	43	10089
1379	235.58	6	0	{"brand": "Nike"}	43	10154
1380	235.58	2	0	{"brand": "Nike"}	43	10155
1381	235.58	2	0	{"brand": "Nike"}	43	10156
1382	235.58	6	0	{"brand": "Nike"}	43	10157
1383	235.58	2	0	{"brand": "Nike"}	43	10158
1384	235.58	2	0	{"brand": "Nike"}	43	10159
1385	325.68	3	0	{"brand": "Nike"}	43	10168
1386	325.68	9	0	{"brand": "Nike"}	43	10169
1387	325.68	9	0	{"brand": "Nike"}	43	10170
1388	325.68	3	0	{"brand": "Nike"}	43	10171
1389	325.68	3	0	{"brand": "Nike"}	43	10172
1390	325.68	9	0	{"brand": "Nike"}	43	10173
1391	325.68	9	0	{"brand": "Nike"}	43	10174
1392	325.68	3	0	{"brand": "Nike"}	43	10175
1393	188.14	6	0	{"brand": "Nike"}	43	10228
1394	188.14	18	0	{"brand": "Nike"}	43	10229
1395	188.14	18	0	{"brand": "Nike"}	43	10230
1396	188.14	6	0	{"brand": "Nike"}	43	10231
1397	188.14	6	0	{"brand": "Nike"}	43	10232
1398	188.14	18	0	{"brand": "Nike"}	43	10233
1399	188.14	18	0	{"brand": "Nike"}	43	10234
1400	188.14	6	0	{"brand": "Nike"}	43	10235
1401	195.55	15	12	{"brand": "Nike"}	43	10330
1402	195.55	5	12	{"brand": "Nike"}	43	10331
1403	195.55	5	12	{"brand": "Nike"}	43	10332
1404	195.55	15	12	{"brand": "Nike"}	43	10333
1405	195.55	5	12	{"brand": "Nike"}	43	10334
1406	195.55	5	12	{"brand": "Nike"}	43	10335
1407	444.22	5	0	{"brand": "Prada"}	44	10030
1408	444.22	15	0	{"brand": "Prada"}	44	10031
1409	444.22	15	0	{"brand": "Prada"}	44	10032
1410	444.22	5	0	{"brand": "Prada"}	44	10033
1411	444.22	5	0	{"brand": "Prada"}	44	10034
1412	444.22	15	0	{"brand": "Prada"}	44	10035
1413	444.22	15	0	{"brand": "Prada"}	44	10036
1414	444.22	5	0	{"brand": "Prada"}	44	10037
1415	298.12	3	32	{"brand": "Prada"}	44	10184
1416	298.12	9	32	{"brand": "Prada"}	44	10185
1417	298.12	9	32	{"brand": "Prada"}	44	10186
1418	298.12	3	32	{"brand": "Prada"}	44	10187
1419	298.12	3	32	{"brand": "Prada"}	44	10188
1420	298.12	9	32	{"brand": "Prada"}	44	10189
1421	298.12	9	32	{"brand": "Prada"}	44	10190
1422	298.12	3	32	{"brand": "Prada"}	44	10191
1423	433.68	7	35	{"brand": "Prada"}	44	10214
1424	433.68	7	35	{"brand": "Prada"}	44	10215
1425	433.68	7	35	{"brand": "Prada"}	44	10216
1426	433.68	7	35	{"brand": "Prada"}	44	10217
1427	433.68	7	35	{"brand": "Prada"}	44	10218
1428	433.68	7	35	{"brand": "Prada"}	44	10219
1429	275.97	2	0	{"brand": "Prada"}	44	10256
1430	275.97	6	0	{"brand": "Prada"}	44	10257
1431	275.97	6	0	{"brand": "Prada"}	44	10258
1432	275.97	2	0	{"brand": "Prada"}	44	10259
1433	275.97	2	0	{"brand": "Prada"}	44	10260
1434	275.97	6	0	{"brand": "Prada"}	44	10261
1435	275.97	6	0	{"brand": "Prada"}	44	10262
1436	275.97	2	0	{"brand": "Prada"}	44	10263
1437	423.33	2	22	{"brand": "Prada"}	44	10272
1438	423.33	6	22	{"brand": "Prada"}	44	10273
1439	423.33	6	22	{"brand": "Prada"}	44	10274
1440	423.33	2	22	{"brand": "Prada"}	44	10275
1441	423.33	2	22	{"brand": "Prada"}	44	10276
1442	423.33	6	22	{"brand": "Prada"}	44	10277
1443	423.33	6	22	{"brand": "Prada"}	44	10278
1444	423.33	2	22	{"brand": "Prada"}	44	10279
1445	301.21	4	0	{"brand": "Zara"}	45	10250
1446	301.21	4	0	{"brand": "Zara"}	45	10251
1447	301.21	4	0	{"brand": "Zara"}	45	10252
1448	301.21	4	0	{"brand": "Zara"}	45	10253
1449	301.21	4	0	{"brand": "Zara"}	45	10254
1450	301.21	4	0	{"brand": "Zara"}	45	10255
1451	307.44	6	0	{"brand": "Zara"}	45	10360
1452	307.44	6	0	{"brand": "Zara"}	45	10361
1453	307.44	6	0	{"brand": "Zara"}	45	10362
1454	307.44	6	0	{"brand": "Zara"}	45	10363
1455	307.44	6	0	{"brand": "Zara"}	45	10364
1456	307.44	6	0	{"brand": "Zara"}	45	10365
1457	154.56	3	0	{"brand": "Zara"}	45	10396
1458	154.56	3	0	{"brand": "Zara"}	45	10397
1459	189.61	5	0	{"brand": "Zara"}	45	10480
1460	189.61	5	0	{"brand": "Zara"}	45	10481
1461	189.61	5	0	{"brand": "Zara"}	45	10482
1462	189.61	5	0	{"brand": "Zara"}	45	10483
1463	189.61	5	0	{"brand": "Zara"}	45	10484
1464	189.61	5	0	{"brand": "Zara"}	45	10485
1465	307.32	3	12	{"brand": "Zara"}	45	10502
1466	307.32	9	12	{"brand": "Zara"}	45	10503
1467	307.32	9	12	{"brand": "Zara"}	45	10504
1468	307.32	3	12	{"brand": "Zara"}	45	10505
1469	307.32	3	12	{"brand": "Zara"}	45	10506
1470	307.32	9	12	{"brand": "Zara"}	45	10507
1471	307.32	9	12	{"brand": "Zara"}	45	10508
1472	307.32	3	12	{"brand": "Zara"}	45	10509
1473	325.12	8	0	{"brand": "Gap"}	46	10018
1474	325.12	8	0	{"brand": "Gap"}	46	10019
1475	325.12	8	0	{"brand": "Gap"}	46	10020
1476	325.12	8	0	{"brand": "Gap"}	46	10021
1477	325.12	8	0	{"brand": "Gap"}	46	10022
1478	325.12	8	0	{"brand": "Gap"}	46	10023
1479	403.31	7	0	{"brand": "Gap"}	46	10074
1480	403.31	21	0	{"brand": "Gap"}	46	10075
1481	403.31	21	0	{"brand": "Gap"}	46	10076
1482	403.31	7	0	{"brand": "Gap"}	46	10077
1483	403.31	7	0	{"brand": "Gap"}	46	10078
1484	403.31	21	0	{"brand": "Gap"}	46	10079
1485	403.31	21	0	{"brand": "Gap"}	46	10080
1486	403.31	7	0	{"brand": "Gap"}	46	10081
1487	163.11	4	0	{"brand": "Gap"}	46	10134
1488	163.11	12	0	{"brand": "Gap"}	46	10135
1489	163.11	12	0	{"brand": "Gap"}	46	10136
1490	163.11	4	0	{"brand": "Gap"}	46	10137
1491	163.11	4	0	{"brand": "Gap"}	46	10138
1492	163.11	12	0	{"brand": "Gap"}	46	10139
1493	163.11	12	0	{"brand": "Gap"}	46	10140
1494	163.11	4	0	{"brand": "Gap"}	46	10141
1495	312.99	6	11	{"brand": "Gap"}	46	10310
1496	312.99	6	11	{"brand": "Gap"}	46	10311
1497	95.00	3	0	{"brand": "Gap"}	46	10414
1498	95.00	3	0	{"brand": "Gap"}	46	10415
1499	301.21	5	14	{"brand": "Zara"}	47	10250
1500	301.21	5	14	{"brand": "Zara"}	47	10251
1501	301.21	5	14	{"brand": "Zara"}	47	10252
1502	301.21	5	14	{"brand": "Zara"}	47	10253
1503	301.21	5	14	{"brand": "Zara"}	47	10254
1504	301.21	5	14	{"brand": "Zara"}	47	10255
1505	307.44	6	0	{"brand": "Zara"}	47	10360
1506	307.44	6	0	{"brand": "Zara"}	47	10361
1507	307.44	6	0	{"brand": "Zara"}	47	10362
1508	307.44	6	0	{"brand": "Zara"}	47	10363
1509	307.44	6	0	{"brand": "Zara"}	47	10364
1510	307.44	6	0	{"brand": "Zara"}	47	10365
1511	154.56	8	0	{"brand": "Zara"}	47	10396
1512	154.56	8	0	{"brand": "Zara"}	47	10397
1513	189.61	8	0	{"brand": "Zara"}	47	10480
1514	189.61	8	0	{"brand": "Zara"}	47	10481
1515	189.61	8	0	{"brand": "Zara"}	47	10482
1516	189.61	8	0	{"brand": "Zara"}	47	10483
1517	189.61	8	0	{"brand": "Zara"}	47	10484
1518	189.61	8	0	{"brand": "Zara"}	47	10485
1519	307.32	5	0	{"brand": "Zara"}	47	10502
1520	307.32	15	0	{"brand": "Zara"}	47	10503
1521	307.32	15	0	{"brand": "Zara"}	47	10504
1522	307.32	5	0	{"brand": "Zara"}	47	10505
1523	307.32	5	0	{"brand": "Zara"}	47	10506
1524	307.32	15	0	{"brand": "Zara"}	47	10507
1525	307.32	15	0	{"brand": "Zara"}	47	10508
1526	307.32	5	0	{"brand": "Zara"}	47	10509
1527	444.22	8	0	{"brand": "Prada"}	48	10030
1528	444.22	24	0	{"brand": "Prada"}	48	10031
1529	444.22	24	0	{"brand": "Prada"}	48	10032
1530	444.22	8	0	{"brand": "Prada"}	48	10033
1531	444.22	8	0	{"brand": "Prada"}	48	10034
1532	444.22	24	0	{"brand": "Prada"}	48	10035
1533	444.22	24	0	{"brand": "Prada"}	48	10036
1534	444.22	8	0	{"brand": "Prada"}	48	10037
1535	298.12	6	12	{"brand": "Prada"}	48	10184
1536	298.12	18	12	{"brand": "Prada"}	48	10185
1537	298.12	18	12	{"brand": "Prada"}	48	10186
1538	298.12	6	12	{"brand": "Prada"}	48	10187
1539	298.12	6	12	{"brand": "Prada"}	48	10188
1540	298.12	18	12	{"brand": "Prada"}	48	10189
1541	298.12	18	12	{"brand": "Prada"}	48	10190
1542	298.12	6	12	{"brand": "Prada"}	48	10191
1543	433.68	6	0	{"brand": "Prada"}	48	10214
1544	433.68	6	0	{"brand": "Prada"}	48	10215
1545	433.68	6	0	{"brand": "Prada"}	48	10216
1546	433.68	6	0	{"brand": "Prada"}	48	10217
1547	433.68	6	0	{"brand": "Prada"}	48	10218
1548	433.68	6	0	{"brand": "Prada"}	48	10219
1549	275.97	6	0	{"brand": "Prada"}	48	10256
1550	275.97	18	0	{"brand": "Prada"}	48	10257
1551	275.97	18	0	{"brand": "Prada"}	48	10258
1552	275.97	6	0	{"brand": "Prada"}	48	10259
1553	275.97	6	0	{"brand": "Prada"}	48	10260
1554	275.97	18	0	{"brand": "Prada"}	48	10261
1555	275.97	18	0	{"brand": "Prada"}	48	10262
1556	275.97	6	0	{"brand": "Prada"}	48	10263
1557	423.33	7	0	{"brand": "Prada"}	48	10272
1558	423.33	21	0	{"brand": "Prada"}	48	10273
1559	423.33	21	0	{"brand": "Prada"}	48	10274
1560	423.33	7	0	{"brand": "Prada"}	48	10275
1561	423.33	7	0	{"brand": "Prada"}	48	10276
1562	423.33	21	0	{"brand": "Prada"}	48	10277
1563	423.33	21	0	{"brand": "Prada"}	48	10278
1564	423.33	7	0	{"brand": "Prada"}	48	10279
1565	151.67	6	0	{"brand": "Levi s"}	49	10000
1566	151.67	6	0	{"brand": "Levi s"}	49	10001
1567	198.17	5	8	{"brand": "Levi s"}	49	10060
1568	198.17	15	8	{"brand": "Levi s"}	49	10061
1569	198.17	15	8	{"brand": "Levi s"}	49	10062
1570	198.17	5	8	{"brand": "Levi s"}	49	10063
1571	198.17	5	8	{"brand": "Levi s"}	49	10064
1572	198.17	15	8	{"brand": "Levi s"}	49	10065
1573	198.17	15	8	{"brand": "Levi s"}	49	10066
1574	198.17	5	8	{"brand": "Levi s"}	49	10067
1575	245.64	6	0	{"brand": "Levi s"}	49	10096
1576	245.64	18	0	{"brand": "Levi s"}	49	10097
1577	245.64	18	0	{"brand": "Levi s"}	49	10098
1578	245.64	6	0	{"brand": "Levi s"}	49	10099
1579	245.64	6	0	{"brand": "Levi s"}	49	10100
1580	245.64	18	0	{"brand": "Levi s"}	49	10101
1581	245.64	18	0	{"brand": "Levi s"}	49	10102
1582	245.64	6	0	{"brand": "Levi s"}	49	10103
1583	154.98	8	7	{"brand": "Levi s"}	49	10104
1584	154.98	24	7	{"brand": "Levi s"}	49	10105
1585	154.98	24	7	{"brand": "Levi s"}	49	10106
1586	154.98	8	7	{"brand": "Levi s"}	49	10107
1587	154.98	8	7	{"brand": "Levi s"}	49	10108
1588	154.98	24	7	{"brand": "Levi s"}	49	10109
1589	154.98	24	7	{"brand": "Levi s"}	49	10110
1590	154.98	8	7	{"brand": "Levi s"}	49	10111
1591	149.69	2	5	{"brand": "Levi s"}	49	10128
1592	149.69	2	5	{"brand": "Levi s"}	49	10129
1593	149.69	2	5	{"brand": "Levi s"}	49	10130
1594	149.69	2	5	{"brand": "Levi s"}	49	10131
1595	149.69	2	5	{"brand": "Levi s"}	49	10132
1596	149.69	2	5	{"brand": "Levi s"}	49	10133
1597	303.70	6	0	{"brand": "Uniqlo"}	50	10002
1598	303.70	18	0	{"brand": "Uniqlo"}	50	10003
1599	303.70	18	0	{"brand": "Uniqlo"}	50	10004
1600	303.70	6	0	{"brand": "Uniqlo"}	50	10005
1601	303.70	6	0	{"brand": "Uniqlo"}	50	10006
1602	303.70	18	0	{"brand": "Uniqlo"}	50	10007
1603	303.70	18	0	{"brand": "Uniqlo"}	50	10008
1604	303.70	6	0	{"brand": "Uniqlo"}	50	10009
1605	465.84	3	0	{"brand": "Uniqlo"}	50	10024
1606	465.84	3	0	{"brand": "Uniqlo"}	50	10025
1607	465.84	3	0	{"brand": "Uniqlo"}	50	10026
1608	465.84	3	0	{"brand": "Uniqlo"}	50	10027
1609	465.84	3	0	{"brand": "Uniqlo"}	50	10028
1610	465.84	3	0	{"brand": "Uniqlo"}	50	10029
1611	223.21	5	13	{"brand": "Uniqlo"}	50	10090
1612	223.21	5	13	{"brand": "Uniqlo"}	50	10091
1613	223.21	5	13	{"brand": "Uniqlo"}	50	10092
1614	223.21	5	13	{"brand": "Uniqlo"}	50	10093
1615	223.21	5	13	{"brand": "Uniqlo"}	50	10094
1616	223.21	5	13	{"brand": "Uniqlo"}	50	10095
1617	100.62	7	0	{"brand": "Uniqlo"}	50	10126
1618	100.62	7	0	{"brand": "Uniqlo"}	50	10127
1619	230.16	21	9	{"brand": "Uniqlo"}	50	10148
1620	230.16	7	9	{"brand": "Uniqlo"}	50	10149
1621	230.16	7	9	{"brand": "Uniqlo"}	50	10150
1622	230.16	21	9	{"brand": "Uniqlo"}	50	10151
1623	230.16	7	9	{"brand": "Uniqlo"}	50	10152
1624	230.16	7	9	{"brand": "Uniqlo"}	50	10153
1625	151.67	6	14	{"brand": "Levi s"}	51	10000
1626	151.67	6	14	{"brand": "Levi s"}	51	10001
1627	198.17	4	0	{"brand": "Levi s"}	51	10060
1628	198.17	12	0	{"brand": "Levi s"}	51	10061
1629	198.17	12	0	{"brand": "Levi s"}	51	10062
1630	198.17	4	0	{"brand": "Levi s"}	51	10063
1631	198.17	4	0	{"brand": "Levi s"}	51	10064
1632	198.17	12	0	{"brand": "Levi s"}	51	10065
1633	198.17	12	0	{"brand": "Levi s"}	51	10066
1634	198.17	4	0	{"brand": "Levi s"}	51	10067
1635	245.64	5	0	{"brand": "Levi s"}	51	10096
1636	245.64	15	0	{"brand": "Levi s"}	51	10097
1637	245.64	15	0	{"brand": "Levi s"}	51	10098
1638	245.64	5	0	{"brand": "Levi s"}	51	10099
1639	245.64	5	0	{"brand": "Levi s"}	51	10100
1640	245.64	15	0	{"brand": "Levi s"}	51	10101
1641	245.64	15	0	{"brand": "Levi s"}	51	10102
1642	245.64	5	0	{"brand": "Levi s"}	51	10103
1643	154.98	2	0	{"brand": "Levi s"}	51	10104
1644	154.98	6	0	{"brand": "Levi s"}	51	10105
1645	154.98	6	0	{"brand": "Levi s"}	51	10106
1646	154.98	2	0	{"brand": "Levi s"}	51	10107
1647	154.98	2	0	{"brand": "Levi s"}	51	10108
1648	154.98	6	0	{"brand": "Levi s"}	51	10109
1649	154.98	6	0	{"brand": "Levi s"}	51	10110
1650	154.98	2	0	{"brand": "Levi s"}	51	10111
1651	149.69	7	0	{"brand": "Levi s"}	51	10128
1652	149.69	7	0	{"brand": "Levi s"}	51	10129
1653	149.69	7	0	{"brand": "Levi s"}	51	10130
1654	149.69	7	0	{"brand": "Levi s"}	51	10131
1655	149.69	7	0	{"brand": "Levi s"}	51	10132
1656	149.69	7	0	{"brand": "Levi s"}	51	10133
1657	151.67	4	0	{"brand": "Levi s"}	52	10000
1658	151.67	4	0	{"brand": "Levi s"}	52	10001
1659	198.17	6	39	{"brand": "Levi s"}	52	10060
1660	198.17	18	39	{"brand": "Levi s"}	52	10061
1661	198.17	18	39	{"brand": "Levi s"}	52	10062
1662	198.17	6	39	{"brand": "Levi s"}	52	10063
1663	198.17	6	39	{"brand": "Levi s"}	52	10064
1664	198.17	18	39	{"brand": "Levi s"}	52	10065
1665	198.17	18	39	{"brand": "Levi s"}	52	10066
1666	198.17	6	39	{"brand": "Levi s"}	52	10067
1667	245.64	8	0	{"brand": "Levi s"}	52	10096
1668	245.64	24	0	{"brand": "Levi s"}	52	10097
1669	245.64	24	0	{"brand": "Levi s"}	52	10098
1670	245.64	8	0	{"brand": "Levi s"}	52	10099
1671	245.64	8	0	{"brand": "Levi s"}	52	10100
1672	245.64	24	0	{"brand": "Levi s"}	52	10101
1673	245.64	24	0	{"brand": "Levi s"}	52	10102
1674	245.64	8	0	{"brand": "Levi s"}	52	10103
1675	154.98	8	33	{"brand": "Levi s"}	52	10104
1676	154.98	24	33	{"brand": "Levi s"}	52	10105
1677	154.98	24	33	{"brand": "Levi s"}	52	10106
1678	154.98	8	33	{"brand": "Levi s"}	52	10107
1679	154.98	8	33	{"brand": "Levi s"}	52	10108
1680	154.98	24	33	{"brand": "Levi s"}	52	10109
1681	154.98	24	33	{"brand": "Levi s"}	52	10110
1682	154.98	8	33	{"brand": "Levi s"}	52	10111
1683	149.69	2	9	{"brand": "Levi s"}	52	10128
1684	149.69	2	9	{"brand": "Levi s"}	52	10129
1685	149.69	2	9	{"brand": "Levi s"}	52	10130
1686	149.69	2	9	{"brand": "Levi s"}	52	10131
1687	149.69	2	9	{"brand": "Levi s"}	52	10132
1688	149.69	2	9	{"brand": "Levi s"}	52	10133
1689	69.51	6	0	{"brand": "H&M"}	53	10010
1690	69.51	18	0	{"brand": "H&M"}	53	10011
1691	69.51	18	0	{"brand": "H&M"}	53	10012
1692	69.51	6	0	{"brand": "H&M"}	53	10013
1693	69.51	6	0	{"brand": "H&M"}	53	10014
1694	69.51	18	0	{"brand": "H&M"}	53	10015
1695	69.51	18	0	{"brand": "H&M"}	53	10016
1696	69.51	6	0	{"brand": "H&M"}	53	10017
1697	458.84	8	0	{"brand": "H&M"}	53	10046
1698	458.84	8	0	{"brand": "H&M"}	53	10047
1699	458.84	8	0	{"brand": "H&M"}	53	10048
1700	458.84	8	0	{"brand": "H&M"}	53	10049
1701	458.84	8	0	{"brand": "H&M"}	53	10050
1702	458.84	8	0	{"brand": "H&M"}	53	10051
1703	341.49	8	22	{"brand": "H&M"}	53	10118
1704	341.49	24	22	{"brand": "H&M"}	53	10119
1705	341.49	24	22	{"brand": "H&M"}	53	10120
1706	341.49	8	22	{"brand": "H&M"}	53	10121
1707	341.49	8	22	{"brand": "H&M"}	53	10122
1708	341.49	24	22	{"brand": "H&M"}	53	10123
1709	341.49	24	22	{"brand": "H&M"}	53	10124
1710	341.49	8	22	{"brand": "H&M"}	53	10125
1711	62.10	2	37	{"brand": "H&M"}	53	10142
1712	62.10	2	37	{"brand": "H&M"}	53	10143
1713	62.10	2	37	{"brand": "H&M"}	53	10144
1714	62.10	2	37	{"brand": "H&M"}	53	10145
1715	62.10	2	37	{"brand": "H&M"}	53	10146
1716	62.10	2	37	{"brand": "H&M"}	53	10147
1717	338.07	7	10	{"brand": "H&M"}	53	10206
1718	338.07	21	10	{"brand": "H&M"}	53	10207
1719	338.07	21	10	{"brand": "H&M"}	53	10208
1720	338.07	7	10	{"brand": "H&M"}	53	10209
1721	338.07	7	10	{"brand": "H&M"}	53	10210
1722	338.07	21	10	{"brand": "H&M"}	53	10211
1723	338.07	21	10	{"brand": "H&M"}	53	10212
1724	338.07	7	10	{"brand": "H&M"}	53	10213
1725	89.51	8	11	{"brand": "Nike"}	54	10082
1726	89.51	24	11	{"brand": "Nike"}	54	10083
1727	89.51	24	11	{"brand": "Nike"}	54	10084
1728	89.51	8	11	{"brand": "Nike"}	54	10085
1729	89.51	8	11	{"brand": "Nike"}	54	10086
1730	89.51	24	11	{"brand": "Nike"}	54	10087
1731	89.51	24	11	{"brand": "Nike"}	54	10088
1732	89.51	8	11	{"brand": "Nike"}	54	10089
1733	235.58	21	0	{"brand": "Nike"}	54	10154
1734	235.58	7	0	{"brand": "Nike"}	54	10155
1735	235.58	7	0	{"brand": "Nike"}	54	10156
1736	235.58	21	0	{"brand": "Nike"}	54	10157
1737	235.58	7	0	{"brand": "Nike"}	54	10158
1738	235.58	7	0	{"brand": "Nike"}	54	10159
1739	325.68	6	0	{"brand": "Nike"}	54	10168
1740	325.68	18	0	{"brand": "Nike"}	54	10169
1741	325.68	18	0	{"brand": "Nike"}	54	10170
1742	325.68	6	0	{"brand": "Nike"}	54	10171
1743	325.68	6	0	{"brand": "Nike"}	54	10172
1744	325.68	18	0	{"brand": "Nike"}	54	10173
1745	325.68	18	0	{"brand": "Nike"}	54	10174
1746	325.68	6	0	{"brand": "Nike"}	54	10175
1747	188.14	2	35	{"brand": "Nike"}	54	10228
1748	188.14	6	35	{"brand": "Nike"}	54	10229
1749	188.14	6	35	{"brand": "Nike"}	54	10230
1750	188.14	2	35	{"brand": "Nike"}	54	10231
1751	188.14	2	35	{"brand": "Nike"}	54	10232
1752	188.14	6	35	{"brand": "Nike"}	54	10233
1753	188.14	6	35	{"brand": "Nike"}	54	10234
1754	188.14	2	35	{"brand": "Nike"}	54	10235
1755	195.55	9	0	{"brand": "Nike"}	54	10330
1756	195.55	3	0	{"brand": "Nike"}	54	10331
1757	195.55	3	0	{"brand": "Nike"}	54	10332
1758	195.55	9	0	{"brand": "Nike"}	54	10333
1759	195.55	3	0	{"brand": "Nike"}	54	10334
1760	195.55	3	0	{"brand": "Nike"}	54	10335
1761	325.12	7	0	{"brand": "Gap"}	55	10018
1762	325.12	7	0	{"brand": "Gap"}	55	10019
1763	325.12	7	0	{"brand": "Gap"}	55	10020
1764	325.12	7	0	{"brand": "Gap"}	55	10021
1765	325.12	7	0	{"brand": "Gap"}	55	10022
1766	325.12	7	0	{"brand": "Gap"}	55	10023
1767	403.31	5	0	{"brand": "Gap"}	55	10074
1768	403.31	15	0	{"brand": "Gap"}	55	10075
1769	403.31	15	0	{"brand": "Gap"}	55	10076
1770	403.31	5	0	{"brand": "Gap"}	55	10077
1771	403.31	5	0	{"brand": "Gap"}	55	10078
1772	403.31	15	0	{"brand": "Gap"}	55	10079
1773	403.31	15	0	{"brand": "Gap"}	55	10080
1774	403.31	5	0	{"brand": "Gap"}	55	10081
1775	163.11	2	0	{"brand": "Gap"}	55	10134
1776	163.11	6	0	{"brand": "Gap"}	55	10135
1777	163.11	6	0	{"brand": "Gap"}	55	10136
1778	163.11	2	0	{"brand": "Gap"}	55	10137
1779	163.11	2	0	{"brand": "Gap"}	55	10138
1780	163.11	6	0	{"brand": "Gap"}	55	10139
1781	163.11	6	0	{"brand": "Gap"}	55	10140
1782	163.11	2	0	{"brand": "Gap"}	55	10141
1783	312.99	3	0	{"brand": "Gap"}	55	10310
1784	312.99	3	0	{"brand": "Gap"}	55	10311
1785	95.00	2	9	{"brand": "Gap"}	55	10414
1786	95.00	2	9	{"brand": "Gap"}	55	10415
1787	151.67	2	6	{"brand": "Levi s"}	56	10000
1788	151.67	2	6	{"brand": "Levi s"}	56	10001
1789	198.17	7	8	{"brand": "Levi s"}	56	10060
1790	198.17	21	8	{"brand": "Levi s"}	56	10061
1791	198.17	21	8	{"brand": "Levi s"}	56	10062
1792	198.17	7	8	{"brand": "Levi s"}	56	10063
1793	198.17	7	8	{"brand": "Levi s"}	56	10064
1794	198.17	21	8	{"brand": "Levi s"}	56	10065
1795	198.17	21	8	{"brand": "Levi s"}	56	10066
1796	198.17	7	8	{"brand": "Levi s"}	56	10067
1797	245.64	5	0	{"brand": "Levi s"}	56	10096
1798	245.64	15	0	{"brand": "Levi s"}	56	10097
1799	245.64	15	0	{"brand": "Levi s"}	56	10098
1800	245.64	5	0	{"brand": "Levi s"}	56	10099
1801	245.64	5	0	{"brand": "Levi s"}	56	10100
1802	245.64	15	0	{"brand": "Levi s"}	56	10101
1803	245.64	15	0	{"brand": "Levi s"}	56	10102
1804	245.64	5	0	{"brand": "Levi s"}	56	10103
1805	154.98	8	12	{"brand": "Levi s"}	56	10104
1806	154.98	24	12	{"brand": "Levi s"}	56	10105
1807	154.98	24	12	{"brand": "Levi s"}	56	10106
1808	154.98	8	12	{"brand": "Levi s"}	56	10107
1809	154.98	8	12	{"brand": "Levi s"}	56	10108
1810	154.98	24	12	{"brand": "Levi s"}	56	10109
1811	154.98	24	12	{"brand": "Levi s"}	56	10110
1812	154.98	8	12	{"brand": "Levi s"}	56	10111
1813	149.69	5	0	{"brand": "Levi s"}	56	10128
1814	149.69	5	0	{"brand": "Levi s"}	56	10129
1815	149.69	5	0	{"brand": "Levi s"}	56	10130
1816	149.69	5	0	{"brand": "Levi s"}	56	10131
1817	149.69	5	0	{"brand": "Levi s"}	56	10132
1818	149.69	5	0	{"brand": "Levi s"}	56	10133
1819	40.97	8	0	{"brand": "Gucci"}	57	10192
1820	40.97	24	0	{"brand": "Gucci"}	57	10193
1821	40.97	24	0	{"brand": "Gucci"}	57	10194
1822	40.97	8	0	{"brand": "Gucci"}	57	10195
1823	40.97	8	0	{"brand": "Gucci"}	57	10196
1824	40.97	24	0	{"brand": "Gucci"}	57	10197
1825	40.97	24	0	{"brand": "Gucci"}	57	10198
1826	40.97	8	0	{"brand": "Gucci"}	57	10199
1827	144.22	4	5	{"brand": "Gucci"}	57	10200
1828	144.22	4	5	{"brand": "Gucci"}	57	10201
1829	144.22	4	5	{"brand": "Gucci"}	57	10202
1830	144.22	4	5	{"brand": "Gucci"}	57	10203
1831	144.22	4	5	{"brand": "Gucci"}	57	10204
1832	144.22	4	5	{"brand": "Gucci"}	57	10205
1833	114.66	7	0	{"brand": "Gucci"}	57	10220
1834	114.66	21	0	{"brand": "Gucci"}	57	10221
1835	114.66	21	0	{"brand": "Gucci"}	57	10222
1836	114.66	7	0	{"brand": "Gucci"}	57	10223
1837	114.66	7	0	{"brand": "Gucci"}	57	10224
1838	114.66	21	0	{"brand": "Gucci"}	57	10225
1839	114.66	21	0	{"brand": "Gucci"}	57	10226
1840	114.66	7	0	{"brand": "Gucci"}	57	10227
1841	180.30	7	0	{"brand": "Gucci"}	57	10454
1842	180.30	21	0	{"brand": "Gucci"}	57	10455
1843	180.30	21	0	{"brand": "Gucci"}	57	10456
1844	180.30	7	0	{"brand": "Gucci"}	57	10457
1845	180.30	7	0	{"brand": "Gucci"}	57	10458
1846	180.30	21	0	{"brand": "Gucci"}	57	10459
1847	180.30	21	0	{"brand": "Gucci"}	57	10460
1848	180.30	7	0	{"brand": "Gucci"}	57	10461
1849	307.41	8	10	{"brand": "Gucci"}	57	10594
1850	307.41	24	10	{"brand": "Gucci"}	57	10595
1851	307.41	24	10	{"brand": "Gucci"}	57	10596
1852	307.41	8	10	{"brand": "Gucci"}	57	10597
1853	307.41	8	10	{"brand": "Gucci"}	57	10598
1854	307.41	24	10	{"brand": "Gucci"}	57	10599
1855	307.41	24	10	{"brand": "Gucci"}	57	10600
1856	307.41	8	10	{"brand": "Gucci"}	57	10601
1857	69.51	6	0	{"brand": "H&M"}	58	10010
1858	69.51	18	0	{"brand": "H&M"}	58	10011
1859	69.51	18	0	{"brand": "H&M"}	58	10012
1860	69.51	6	0	{"brand": "H&M"}	58	10013
1861	69.51	6	0	{"brand": "H&M"}	58	10014
1862	69.51	18	0	{"brand": "H&M"}	58	10015
1863	69.51	18	0	{"brand": "H&M"}	58	10016
1864	69.51	6	0	{"brand": "H&M"}	58	10017
1865	458.84	8	0	{"brand": "H&M"}	58	10046
1866	458.84	8	0	{"brand": "H&M"}	58	10047
1867	458.84	8	0	{"brand": "H&M"}	58	10048
1868	458.84	8	0	{"brand": "H&M"}	58	10049
1869	458.84	8	0	{"brand": "H&M"}	58	10050
1870	458.84	8	0	{"brand": "H&M"}	58	10051
1871	341.49	8	12	{"brand": "H&M"}	58	10118
1872	341.49	24	12	{"brand": "H&M"}	58	10119
1873	341.49	24	12	{"brand": "H&M"}	58	10120
1874	341.49	8	12	{"brand": "H&M"}	58	10121
1875	341.49	8	12	{"brand": "H&M"}	58	10122
1876	341.49	24	12	{"brand": "H&M"}	58	10123
1877	341.49	24	12	{"brand": "H&M"}	58	10124
1878	341.49	8	12	{"brand": "H&M"}	58	10125
1879	62.10	7	0	{"brand": "H&M"}	58	10142
1880	62.10	7	0	{"brand": "H&M"}	58	10143
1881	62.10	7	0	{"brand": "H&M"}	58	10144
1882	62.10	7	0	{"brand": "H&M"}	58	10145
1883	62.10	7	0	{"brand": "H&M"}	58	10146
1884	62.10	7	0	{"brand": "H&M"}	58	10147
1885	338.07	7	0	{"brand": "H&M"}	58	10206
1886	338.07	21	0	{"brand": "H&M"}	58	10207
1887	338.07	21	0	{"brand": "H&M"}	58	10208
1888	338.07	7	0	{"brand": "H&M"}	58	10209
1889	338.07	7	0	{"brand": "H&M"}	58	10210
1890	338.07	21	0	{"brand": "H&M"}	58	10211
1891	338.07	21	0	{"brand": "H&M"}	58	10212
1892	338.07	7	0	{"brand": "H&M"}	58	10213
1893	325.12	4	0	{"brand": "Gap"}	59	10018
1894	325.12	4	0	{"brand": "Gap"}	59	10019
1895	325.12	4	0	{"brand": "Gap"}	59	10020
1896	325.12	4	0	{"brand": "Gap"}	59	10021
1897	325.12	4	0	{"brand": "Gap"}	59	10022
1898	325.12	4	0	{"brand": "Gap"}	59	10023
1899	403.31	5	0	{"brand": "Gap"}	59	10074
1900	403.31	15	0	{"brand": "Gap"}	59	10075
1901	403.31	15	0	{"brand": "Gap"}	59	10076
1902	403.31	5	0	{"brand": "Gap"}	59	10077
1903	403.31	5	0	{"brand": "Gap"}	59	10078
1904	403.31	15	0	{"brand": "Gap"}	59	10079
1905	403.31	15	0	{"brand": "Gap"}	59	10080
1906	403.31	5	0	{"brand": "Gap"}	59	10081
1907	163.11	8	6	{"brand": "Gap"}	59	10134
1908	163.11	24	6	{"brand": "Gap"}	59	10135
1909	163.11	24	6	{"brand": "Gap"}	59	10136
1910	163.11	8	6	{"brand": "Gap"}	59	10137
1911	163.11	8	6	{"brand": "Gap"}	59	10138
1912	163.11	24	6	{"brand": "Gap"}	59	10139
1913	163.11	24	6	{"brand": "Gap"}	59	10140
1914	163.11	8	6	{"brand": "Gap"}	59	10141
1915	312.99	3	0	{"brand": "Gap"}	59	10310
1916	312.99	3	0	{"brand": "Gap"}	59	10311
1917	95.00	7	0	{"brand": "Gap"}	59	10414
1918	95.00	7	0	{"brand": "Gap"}	59	10415
1919	301.21	5	0	{"brand": "Zara"}	60	10250
1920	301.21	5	0	{"brand": "Zara"}	60	10251
1921	301.21	5	0	{"brand": "Zara"}	60	10252
1922	301.21	5	0	{"brand": "Zara"}	60	10253
1923	301.21	5	0	{"brand": "Zara"}	60	10254
1924	301.21	5	0	{"brand": "Zara"}	60	10255
1925	307.44	2	10	{"brand": "Zara"}	60	10360
1926	307.44	2	10	{"brand": "Zara"}	60	10361
1927	307.44	2	10	{"brand": "Zara"}	60	10362
1928	307.44	2	10	{"brand": "Zara"}	60	10363
1929	307.44	2	10	{"brand": "Zara"}	60	10364
1930	307.44	2	10	{"brand": "Zara"}	60	10365
1931	154.56	6	0	{"brand": "Zara"}	60	10396
1932	154.56	6	0	{"brand": "Zara"}	60	10397
1933	189.61	8	0	{"brand": "Zara"}	60	10480
1934	189.61	8	0	{"brand": "Zara"}	60	10481
1935	189.61	8	0	{"brand": "Zara"}	60	10482
1936	189.61	8	0	{"brand": "Zara"}	60	10483
1937	189.61	8	0	{"brand": "Zara"}	60	10484
1938	189.61	8	0	{"brand": "Zara"}	60	10485
1939	307.32	6	0	{"brand": "Zara"}	60	10502
1940	307.32	18	0	{"brand": "Zara"}	60	10503
1941	307.32	18	0	{"brand": "Zara"}	60	10504
1942	307.32	6	0	{"brand": "Zara"}	60	10505
1943	307.32	6	0	{"brand": "Zara"}	60	10506
1944	307.32	18	0	{"brand": "Zara"}	60	10507
1945	307.32	18	0	{"brand": "Zara"}	60	10508
1946	307.32	6	0	{"brand": "Zara"}	60	10509
1947	292.99	6	0	{"brand": "Adidas"}	61	10068
1948	292.99	6	0	{"brand": "Adidas"}	61	10069
1949	292.99	6	0	{"brand": "Adidas"}	61	10070
1950	292.99	6	0	{"brand": "Adidas"}	61	10071
1951	292.99	6	0	{"brand": "Adidas"}	61	10072
1952	292.99	6	0	{"brand": "Adidas"}	61	10073
1953	431.66	3	6	{"brand": "Adidas"}	61	10112
1954	431.66	3	6	{"brand": "Adidas"}	61	10113
1955	431.66	3	6	{"brand": "Adidas"}	61	10114
1956	431.66	3	6	{"brand": "Adidas"}	61	10115
1957	431.66	3	6	{"brand": "Adidas"}	61	10116
1958	431.66	3	6	{"brand": "Adidas"}	61	10117
1959	405.32	6	0	{"brand": "Adidas"}	61	10160
1960	405.32	18	0	{"brand": "Adidas"}	61	10161
1961	405.32	18	0	{"brand": "Adidas"}	61	10162
1962	405.32	6	0	{"brand": "Adidas"}	61	10163
1963	405.32	6	0	{"brand": "Adidas"}	61	10164
1964	405.32	18	0	{"brand": "Adidas"}	61	10165
1965	405.32	18	0	{"brand": "Adidas"}	61	10166
1966	405.32	6	0	{"brand": "Adidas"}	61	10167
1967	276.94	7	0	{"brand": "Adidas"}	61	10286
1968	276.94	21	0	{"brand": "Adidas"}	61	10287
1969	276.94	21	0	{"brand": "Adidas"}	61	10288
1970	276.94	7	0	{"brand": "Adidas"}	61	10289
1971	276.94	7	0	{"brand": "Adidas"}	61	10290
1972	276.94	21	0	{"brand": "Adidas"}	61	10291
1973	276.94	21	0	{"brand": "Adidas"}	61	10292
1974	276.94	7	0	{"brand": "Adidas"}	61	10293
1975	298.66	5	0	{"brand": "Adidas"}	61	10294
1976	298.66	15	0	{"brand": "Adidas"}	61	10295
1977	298.66	15	0	{"brand": "Adidas"}	61	10296
1978	298.66	5	0	{"brand": "Adidas"}	61	10297
1979	298.66	5	0	{"brand": "Adidas"}	61	10298
1980	298.66	15	0	{"brand": "Adidas"}	61	10299
1981	298.66	15	0	{"brand": "Adidas"}	61	10300
1982	298.66	5	0	{"brand": "Adidas"}	61	10301
1983	303.70	8	34	{"brand": "Uniqlo"}	62	10002
1984	303.70	24	34	{"brand": "Uniqlo"}	62	10003
1985	303.70	24	34	{"brand": "Uniqlo"}	62	10004
1986	303.70	8	34	{"brand": "Uniqlo"}	62	10005
1987	303.70	8	34	{"brand": "Uniqlo"}	62	10006
1988	303.70	24	34	{"brand": "Uniqlo"}	62	10007
1989	303.70	24	34	{"brand": "Uniqlo"}	62	10008
1990	303.70	8	34	{"brand": "Uniqlo"}	62	10009
1991	465.84	5	0	{"brand": "Uniqlo"}	62	10024
1992	465.84	5	0	{"brand": "Uniqlo"}	62	10025
1993	465.84	5	0	{"brand": "Uniqlo"}	62	10026
1994	465.84	5	0	{"brand": "Uniqlo"}	62	10027
1995	465.84	5	0	{"brand": "Uniqlo"}	62	10028
1996	465.84	5	0	{"brand": "Uniqlo"}	62	10029
1997	223.21	4	25	{"brand": "Uniqlo"}	62	10090
1998	223.21	4	25	{"brand": "Uniqlo"}	62	10091
1999	223.21	4	25	{"brand": "Uniqlo"}	62	10092
2000	223.21	4	25	{"brand": "Uniqlo"}	62	10093
2001	223.21	4	25	{"brand": "Uniqlo"}	62	10094
2002	223.21	4	25	{"brand": "Uniqlo"}	62	10095
2003	100.62	7	0	{"brand": "Uniqlo"}	62	10126
2004	100.62	7	0	{"brand": "Uniqlo"}	62	10127
2005	230.16	9	0	{"brand": "Uniqlo"}	62	10148
2006	230.16	3	0	{"brand": "Uniqlo"}	62	10149
2007	230.16	3	0	{"brand": "Uniqlo"}	62	10150
2008	230.16	9	0	{"brand": "Uniqlo"}	62	10151
2009	230.16	3	0	{"brand": "Uniqlo"}	62	10152
2010	230.16	3	0	{"brand": "Uniqlo"}	62	10153
2011	292.99	8	27	{"brand": "Adidas"}	63	10068
2012	292.99	8	27	{"brand": "Adidas"}	63	10069
2013	292.99	8	27	{"brand": "Adidas"}	63	10070
2014	292.99	8	27	{"brand": "Adidas"}	63	10071
2015	292.99	8	27	{"brand": "Adidas"}	63	10072
2016	292.99	8	27	{"brand": "Adidas"}	63	10073
2017	431.66	4	33	{"brand": "Adidas"}	63	10112
2018	431.66	4	33	{"brand": "Adidas"}	63	10113
2019	431.66	4	33	{"brand": "Adidas"}	63	10114
2020	431.66	4	33	{"brand": "Adidas"}	63	10115
2021	431.66	4	33	{"brand": "Adidas"}	63	10116
2022	431.66	4	33	{"brand": "Adidas"}	63	10117
2023	405.32	3	0	{"brand": "Adidas"}	63	10160
2024	405.32	9	0	{"brand": "Adidas"}	63	10161
2025	405.32	9	0	{"brand": "Adidas"}	63	10162
2026	405.32	3	0	{"brand": "Adidas"}	63	10163
2027	405.32	3	0	{"brand": "Adidas"}	63	10164
2028	405.32	9	0	{"brand": "Adidas"}	63	10165
2029	405.32	9	0	{"brand": "Adidas"}	63	10166
2030	405.32	3	0	{"brand": "Adidas"}	63	10167
2031	276.94	3	0	{"brand": "Adidas"}	63	10286
2032	276.94	9	0	{"brand": "Adidas"}	63	10287
2033	276.94	9	0	{"brand": "Adidas"}	63	10288
2034	276.94	3	0	{"brand": "Adidas"}	63	10289
2035	276.94	3	0	{"brand": "Adidas"}	63	10290
2036	276.94	9	0	{"brand": "Adidas"}	63	10291
2037	276.94	9	0	{"brand": "Adidas"}	63	10292
2038	276.94	3	0	{"brand": "Adidas"}	63	10293
2039	298.66	3	0	{"brand": "Adidas"}	63	10294
2040	298.66	9	0	{"brand": "Adidas"}	63	10295
2041	298.66	9	0	{"brand": "Adidas"}	63	10296
2042	298.66	3	0	{"brand": "Adidas"}	63	10297
2043	298.66	3	0	{"brand": "Adidas"}	63	10298
2044	298.66	9	0	{"brand": "Adidas"}	63	10299
2045	298.66	9	0	{"brand": "Adidas"}	63	10300
2046	298.66	3	0	{"brand": "Adidas"}	63	10301
2047	151.67	8	0	{"brand": "Levi s"}	64	10000
2048	151.67	8	0	{"brand": "Levi s"}	64	10001
2049	198.17	6	0	{"brand": "Levi s"}	64	10060
2050	198.17	18	0	{"brand": "Levi s"}	64	10061
2051	198.17	18	0	{"brand": "Levi s"}	64	10062
2052	198.17	6	0	{"brand": "Levi s"}	64	10063
2053	198.17	6	0	{"brand": "Levi s"}	64	10064
2054	198.17	18	0	{"brand": "Levi s"}	64	10065
2055	198.17	18	0	{"brand": "Levi s"}	64	10066
2056	198.17	6	0	{"brand": "Levi s"}	64	10067
2057	245.64	5	0	{"brand": "Levi s"}	64	10096
2058	245.64	15	0	{"brand": "Levi s"}	64	10097
2059	245.64	15	0	{"brand": "Levi s"}	64	10098
2060	245.64	5	0	{"brand": "Levi s"}	64	10099
2061	245.64	5	0	{"brand": "Levi s"}	64	10100
2062	245.64	15	0	{"brand": "Levi s"}	64	10101
2063	245.64	15	0	{"brand": "Levi s"}	64	10102
2064	245.64	5	0	{"brand": "Levi s"}	64	10103
2065	154.98	6	24	{"brand": "Levi s"}	64	10104
2066	154.98	18	24	{"brand": "Levi s"}	64	10105
2067	154.98	18	24	{"brand": "Levi s"}	64	10106
2068	154.98	6	24	{"brand": "Levi s"}	64	10107
2069	154.98	6	24	{"brand": "Levi s"}	64	10108
2070	154.98	18	24	{"brand": "Levi s"}	64	10109
2071	154.98	18	24	{"brand": "Levi s"}	64	10110
2072	154.98	6	24	{"brand": "Levi s"}	64	10111
2073	149.69	5	0	{"brand": "Levi s"}	64	10128
2074	149.69	5	0	{"brand": "Levi s"}	64	10129
2075	149.69	5	0	{"brand": "Levi s"}	64	10130
2076	149.69	5	0	{"brand": "Levi s"}	64	10131
2077	149.69	5	0	{"brand": "Levi s"}	64	10132
2078	149.69	5	0	{"brand": "Levi s"}	64	10133
2079	151.67	3	0	{"brand": "Levi s"}	65	10000
2080	151.67	3	0	{"brand": "Levi s"}	65	10001
2081	198.17	6	12	{"brand": "Levi s"}	65	10060
2082	198.17	18	12	{"brand": "Levi s"}	65	10061
2083	198.17	18	12	{"brand": "Levi s"}	65	10062
2084	198.17	6	12	{"brand": "Levi s"}	65	10063
2085	198.17	6	12	{"brand": "Levi s"}	65	10064
2086	198.17	18	12	{"brand": "Levi s"}	65	10065
2087	198.17	18	12	{"brand": "Levi s"}	65	10066
2088	198.17	6	12	{"brand": "Levi s"}	65	10067
2089	245.64	6	0	{"brand": "Levi s"}	65	10096
2090	245.64	18	0	{"brand": "Levi s"}	65	10097
2091	245.64	18	0	{"brand": "Levi s"}	65	10098
2092	245.64	6	0	{"brand": "Levi s"}	65	10099
2093	245.64	6	0	{"brand": "Levi s"}	65	10100
2094	245.64	18	0	{"brand": "Levi s"}	65	10101
2095	245.64	18	0	{"brand": "Levi s"}	65	10102
2096	245.64	6	0	{"brand": "Levi s"}	65	10103
2097	154.98	2	8	{"brand": "Levi s"}	65	10104
2098	154.98	6	8	{"brand": "Levi s"}	65	10105
2099	154.98	6	8	{"brand": "Levi s"}	65	10106
2100	154.98	2	8	{"brand": "Levi s"}	65	10107
2101	154.98	2	8	{"brand": "Levi s"}	65	10108
2102	154.98	6	8	{"brand": "Levi s"}	65	10109
2103	154.98	6	8	{"brand": "Levi s"}	65	10110
2104	154.98	2	8	{"brand": "Levi s"}	65	10111
2105	149.69	4	5	{"brand": "Levi s"}	65	10128
2106	149.69	4	5	{"brand": "Levi s"}	65	10129
2107	149.69	4	5	{"brand": "Levi s"}	65	10130
2108	149.69	4	5	{"brand": "Levi s"}	65	10131
2109	149.69	4	5	{"brand": "Levi s"}	65	10132
2110	149.69	4	5	{"brand": "Levi s"}	65	10133
2111	303.70	2	11	{"brand": "Uniqlo"}	66	10002
2112	303.70	6	11	{"brand": "Uniqlo"}	66	10003
2113	303.70	6	11	{"brand": "Uniqlo"}	66	10004
2114	303.70	2	11	{"brand": "Uniqlo"}	66	10005
2115	303.70	2	11	{"brand": "Uniqlo"}	66	10006
2116	303.70	6	11	{"brand": "Uniqlo"}	66	10007
2117	303.70	6	11	{"brand": "Uniqlo"}	66	10008
2118	303.70	2	11	{"brand": "Uniqlo"}	66	10009
2119	465.84	7	0	{"brand": "Uniqlo"}	66	10024
2120	465.84	7	0	{"brand": "Uniqlo"}	66	10025
2121	465.84	7	0	{"brand": "Uniqlo"}	66	10026
2122	465.84	7	0	{"brand": "Uniqlo"}	66	10027
2123	465.84	7	0	{"brand": "Uniqlo"}	66	10028
2124	465.84	7	0	{"brand": "Uniqlo"}	66	10029
2125	223.21	7	10	{"brand": "Uniqlo"}	66	10090
2126	223.21	7	10	{"brand": "Uniqlo"}	66	10091
2127	223.21	7	10	{"brand": "Uniqlo"}	66	10092
2128	223.21	7	10	{"brand": "Uniqlo"}	66	10093
2129	223.21	7	10	{"brand": "Uniqlo"}	66	10094
2130	223.21	7	10	{"brand": "Uniqlo"}	66	10095
2131	100.62	4	0	{"brand": "Uniqlo"}	66	10126
2132	100.62	4	0	{"brand": "Uniqlo"}	66	10127
2133	230.16	12	0	{"brand": "Uniqlo"}	66	10148
2134	230.16	4	0	{"brand": "Uniqlo"}	66	10149
2135	230.16	4	0	{"brand": "Uniqlo"}	66	10150
2136	230.16	12	0	{"brand": "Uniqlo"}	66	10151
2137	230.16	4	0	{"brand": "Uniqlo"}	66	10152
2138	230.16	4	0	{"brand": "Uniqlo"}	66	10153
2139	65.55	2	5	{"brand": "Diesel"}	67	10038
2140	65.55	6	5	{"brand": "Diesel"}	67	10039
2141	65.55	6	5	{"brand": "Diesel"}	67	10040
2142	65.55	2	5	{"brand": "Diesel"}	67	10041
2143	65.55	2	5	{"brand": "Diesel"}	67	10042
2144	65.55	6	5	{"brand": "Diesel"}	67	10043
2145	65.55	6	5	{"brand": "Diesel"}	67	10044
2146	65.55	2	5	{"brand": "Diesel"}	67	10045
2147	30.20	6	6	{"brand": "Diesel"}	67	10052
2148	30.20	18	6	{"brand": "Diesel"}	67	10053
2149	30.20	18	6	{"brand": "Diesel"}	67	10054
2150	30.20	6	6	{"brand": "Diesel"}	67	10055
2151	30.20	6	6	{"brand": "Diesel"}	67	10056
2152	30.20	18	6	{"brand": "Diesel"}	67	10057
2153	30.20	18	6	{"brand": "Diesel"}	67	10058
2154	30.20	6	6	{"brand": "Diesel"}	67	10059
2155	283.79	12	0	{"brand": "Diesel"}	67	10176
2156	283.79	4	0	{"brand": "Diesel"}	67	10177
2157	283.79	4	0	{"brand": "Diesel"}	67	10178
2158	283.79	12	0	{"brand": "Diesel"}	67	10179
2159	283.79	4	0	{"brand": "Diesel"}	67	10180
2160	283.79	4	0	{"brand": "Diesel"}	67	10181
2161	40.62	4	0	{"brand": "Diesel"}	67	10236
2162	40.62	12	0	{"brand": "Diesel"}	67	10237
2163	40.62	12	0	{"brand": "Diesel"}	67	10238
2164	40.62	4	0	{"brand": "Diesel"}	67	10239
2165	40.62	4	0	{"brand": "Diesel"}	67	10240
2166	40.62	12	0	{"brand": "Diesel"}	67	10241
2167	40.62	12	0	{"brand": "Diesel"}	67	10242
2168	40.62	4	0	{"brand": "Diesel"}	67	10243
2169	360.34	5	11	{"brand": "Diesel"}	67	10264
2170	360.34	15	11	{"brand": "Diesel"}	67	10265
2171	360.34	15	11	{"brand": "Diesel"}	67	10266
2172	360.34	5	11	{"brand": "Diesel"}	67	10267
2173	360.34	5	11	{"brand": "Diesel"}	67	10268
2174	360.34	15	11	{"brand": "Diesel"}	67	10269
2175	360.34	15	11	{"brand": "Diesel"}	67	10270
2176	360.34	5	11	{"brand": "Diesel"}	67	10271
2177	151.67	7	0	{"brand": "Levi s"}	68	10000
2178	151.67	7	0	{"brand": "Levi s"}	68	10001
2179	198.17	2	13	{"brand": "Levi s"}	68	10060
2180	198.17	6	13	{"brand": "Levi s"}	68	10061
2181	198.17	6	13	{"brand": "Levi s"}	68	10062
2182	198.17	2	13	{"brand": "Levi s"}	68	10063
2183	198.17	2	13	{"brand": "Levi s"}	68	10064
2184	198.17	6	13	{"brand": "Levi s"}	68	10065
2185	198.17	6	13	{"brand": "Levi s"}	68	10066
2186	198.17	2	13	{"brand": "Levi s"}	68	10067
2187	245.64	7	0	{"brand": "Levi s"}	68	10096
2188	245.64	21	0	{"brand": "Levi s"}	68	10097
2189	245.64	21	0	{"brand": "Levi s"}	68	10098
2190	245.64	7	0	{"brand": "Levi s"}	68	10099
2191	245.64	7	0	{"brand": "Levi s"}	68	10100
2192	245.64	21	0	{"brand": "Levi s"}	68	10101
2193	245.64	21	0	{"brand": "Levi s"}	68	10102
2194	245.64	7	0	{"brand": "Levi s"}	68	10103
2195	154.98	7	0	{"brand": "Levi s"}	68	10104
2196	154.98	21	0	{"brand": "Levi s"}	68	10105
2197	154.98	21	0	{"brand": "Levi s"}	68	10106
2198	154.98	7	0	{"brand": "Levi s"}	68	10107
2199	154.98	7	0	{"brand": "Levi s"}	68	10108
2200	154.98	21	0	{"brand": "Levi s"}	68	10109
2201	154.98	21	0	{"brand": "Levi s"}	68	10110
2202	154.98	7	0	{"brand": "Levi s"}	68	10111
2203	149.69	6	0	{"brand": "Levi s"}	68	10128
2204	149.69	6	0	{"brand": "Levi s"}	68	10129
2205	149.69	6	0	{"brand": "Levi s"}	68	10130
2206	149.69	6	0	{"brand": "Levi s"}	68	10131
2207	149.69	6	0	{"brand": "Levi s"}	68	10132
2208	149.69	6	0	{"brand": "Levi s"}	68	10133
2209	65.55	6	0	{"brand": "Diesel"}	69	10038
2210	65.55	18	0	{"brand": "Diesel"}	69	10039
2211	65.55	18	0	{"brand": "Diesel"}	69	10040
2212	65.55	6	0	{"brand": "Diesel"}	69	10041
2213	65.55	6	0	{"brand": "Diesel"}	69	10042
2214	65.55	18	0	{"brand": "Diesel"}	69	10043
2215	65.55	18	0	{"brand": "Diesel"}	69	10044
2216	65.55	6	0	{"brand": "Diesel"}	69	10045
2217	30.20	8	0	{"brand": "Diesel"}	69	10052
2218	30.20	24	0	{"brand": "Diesel"}	69	10053
2219	30.20	24	0	{"brand": "Diesel"}	69	10054
2220	30.20	8	0	{"brand": "Diesel"}	69	10055
2221	30.20	8	0	{"brand": "Diesel"}	69	10056
2222	30.20	24	0	{"brand": "Diesel"}	69	10057
2223	30.20	24	0	{"brand": "Diesel"}	69	10058
2224	30.20	8	0	{"brand": "Diesel"}	69	10059
2225	283.79	12	0	{"brand": "Diesel"}	69	10176
2226	283.79	4	0	{"brand": "Diesel"}	69	10177
2227	283.79	4	0	{"brand": "Diesel"}	69	10178
2228	283.79	12	0	{"brand": "Diesel"}	69	10179
2229	283.79	4	0	{"brand": "Diesel"}	69	10180
2230	283.79	4	0	{"brand": "Diesel"}	69	10181
2231	40.62	8	0	{"brand": "Diesel"}	69	10236
2232	40.62	24	0	{"brand": "Diesel"}	69	10237
2233	40.62	24	0	{"brand": "Diesel"}	69	10238
2234	40.62	8	0	{"brand": "Diesel"}	69	10239
2235	40.62	8	0	{"brand": "Diesel"}	69	10240
2236	40.62	24	0	{"brand": "Diesel"}	69	10241
2237	40.62	24	0	{"brand": "Diesel"}	69	10242
2238	40.62	8	0	{"brand": "Diesel"}	69	10243
2239	360.34	5	0	{"brand": "Diesel"}	69	10264
2240	360.34	15	0	{"brand": "Diesel"}	69	10265
2241	360.34	15	0	{"brand": "Diesel"}	69	10266
2242	360.34	5	0	{"brand": "Diesel"}	69	10267
2243	360.34	5	0	{"brand": "Diesel"}	69	10268
2244	360.34	15	0	{"brand": "Diesel"}	69	10269
2245	360.34	15	0	{"brand": "Diesel"}	69	10270
2246	360.34	5	0	{"brand": "Diesel"}	69	10271
2247	303.70	7	0	{"brand": "Uniqlo"}	70	10002
2248	303.70	21	0	{"brand": "Uniqlo"}	70	10003
2249	303.70	21	0	{"brand": "Uniqlo"}	70	10004
2250	303.70	7	0	{"brand": "Uniqlo"}	70	10005
2251	303.70	7	0	{"brand": "Uniqlo"}	70	10006
2252	303.70	21	0	{"brand": "Uniqlo"}	70	10007
2253	303.70	21	0	{"brand": "Uniqlo"}	70	10008
2254	303.70	7	0	{"brand": "Uniqlo"}	70	10009
2255	465.84	7	38	{"brand": "Uniqlo"}	70	10024
2256	465.84	7	38	{"brand": "Uniqlo"}	70	10025
2257	465.84	7	38	{"brand": "Uniqlo"}	70	10026
2258	465.84	7	38	{"brand": "Uniqlo"}	70	10027
2259	465.84	7	38	{"brand": "Uniqlo"}	70	10028
2260	465.84	7	38	{"brand": "Uniqlo"}	70	10029
2261	223.21	3	0	{"brand": "Uniqlo"}	70	10090
2262	223.21	3	0	{"brand": "Uniqlo"}	70	10091
2263	223.21	3	0	{"brand": "Uniqlo"}	70	10092
2264	223.21	3	0	{"brand": "Uniqlo"}	70	10093
2265	223.21	3	0	{"brand": "Uniqlo"}	70	10094
2266	223.21	3	0	{"brand": "Uniqlo"}	70	10095
2267	100.62	8	0	{"brand": "Uniqlo"}	70	10126
2268	100.62	8	0	{"brand": "Uniqlo"}	70	10127
2269	230.16	24	30	{"brand": "Uniqlo"}	70	10148
2270	230.16	8	30	{"brand": "Uniqlo"}	70	10149
2271	230.16	8	30	{"brand": "Uniqlo"}	70	10150
2272	230.16	24	30	{"brand": "Uniqlo"}	70	10151
2273	230.16	8	30	{"brand": "Uniqlo"}	70	10152
2274	230.16	8	30	{"brand": "Uniqlo"}	70	10153
2275	325.12	6	0	{"brand": "Gap"}	71	10018
2276	325.12	6	0	{"brand": "Gap"}	71	10019
2277	325.12	6	0	{"brand": "Gap"}	71	10020
2278	325.12	6	0	{"brand": "Gap"}	71	10021
2279	325.12	6	0	{"brand": "Gap"}	71	10022
2280	325.12	6	0	{"brand": "Gap"}	71	10023
2281	403.31	4	0	{"brand": "Gap"}	71	10074
2282	403.31	12	0	{"brand": "Gap"}	71	10075
2283	403.31	12	0	{"brand": "Gap"}	71	10076
2284	403.31	4	0	{"brand": "Gap"}	71	10077
2285	403.31	4	0	{"brand": "Gap"}	71	10078
2286	403.31	12	0	{"brand": "Gap"}	71	10079
2287	403.31	12	0	{"brand": "Gap"}	71	10080
2288	403.31	4	0	{"brand": "Gap"}	71	10081
2289	163.11	7	0	{"brand": "Gap"}	71	10134
2290	163.11	21	0	{"brand": "Gap"}	71	10135
2291	163.11	21	0	{"brand": "Gap"}	71	10136
2292	163.11	7	0	{"brand": "Gap"}	71	10137
2293	163.11	7	0	{"brand": "Gap"}	71	10138
2294	163.11	21	0	{"brand": "Gap"}	71	10139
2295	163.11	21	0	{"brand": "Gap"}	71	10140
2296	163.11	7	0	{"brand": "Gap"}	71	10141
2297	312.99	6	33	{"brand": "Gap"}	71	10310
2298	312.99	6	33	{"brand": "Gap"}	71	10311
2299	95.00	3	9	{"brand": "Gap"}	71	10414
2300	95.00	3	9	{"brand": "Gap"}	71	10415
2301	89.51	6	0	{"brand": "Nike"}	72	10082
2302	89.51	18	0	{"brand": "Nike"}	72	10083
2303	89.51	18	0	{"brand": "Nike"}	72	10084
2304	89.51	6	0	{"brand": "Nike"}	72	10085
2305	89.51	6	0	{"brand": "Nike"}	72	10086
2306	89.51	18	0	{"brand": "Nike"}	72	10087
2307	89.51	18	0	{"brand": "Nike"}	72	10088
2308	89.51	6	0	{"brand": "Nike"}	72	10089
2309	235.58	24	0	{"brand": "Nike"}	72	10154
2310	235.58	8	0	{"brand": "Nike"}	72	10155
2311	235.58	8	0	{"brand": "Nike"}	72	10156
2312	235.58	24	0	{"brand": "Nike"}	72	10157
2313	235.58	8	0	{"brand": "Nike"}	72	10158
2314	235.58	8	0	{"brand": "Nike"}	72	10159
2315	325.68	8	0	{"brand": "Nike"}	72	10168
2316	325.68	24	0	{"brand": "Nike"}	72	10169
2317	325.68	24	0	{"brand": "Nike"}	72	10170
2318	325.68	8	0	{"brand": "Nike"}	72	10171
2319	325.68	8	0	{"brand": "Nike"}	72	10172
2320	325.68	24	0	{"brand": "Nike"}	72	10173
2321	325.68	24	0	{"brand": "Nike"}	72	10174
2322	325.68	8	0	{"brand": "Nike"}	72	10175
2323	188.14	3	0	{"brand": "Nike"}	72	10228
2324	188.14	9	0	{"brand": "Nike"}	72	10229
2325	188.14	9	0	{"brand": "Nike"}	72	10230
2326	188.14	3	0	{"brand": "Nike"}	72	10231
2327	188.14	3	0	{"brand": "Nike"}	72	10232
2328	188.14	9	0	{"brand": "Nike"}	72	10233
2329	188.14	9	0	{"brand": "Nike"}	72	10234
2330	188.14	3	0	{"brand": "Nike"}	72	10235
2331	195.55	9	0	{"brand": "Nike"}	72	10330
2332	195.55	3	0	{"brand": "Nike"}	72	10331
2333	195.55	3	0	{"brand": "Nike"}	72	10332
2334	195.55	9	0	{"brand": "Nike"}	72	10333
2335	195.55	3	0	{"brand": "Nike"}	72	10334
2336	195.55	3	0	{"brand": "Nike"}	72	10335
2337	89.51	6	0	{"brand": "Nike"}	73	10082
2338	89.51	18	0	{"brand": "Nike"}	73	10083
2339	89.51	18	0	{"brand": "Nike"}	73	10084
2340	89.51	6	0	{"brand": "Nike"}	73	10085
2341	89.51	6	0	{"brand": "Nike"}	73	10086
2342	89.51	18	0	{"brand": "Nike"}	73	10087
2343	89.51	18	0	{"brand": "Nike"}	73	10088
2344	89.51	6	0	{"brand": "Nike"}	73	10089
2345	235.58	9	0	{"brand": "Nike"}	73	10154
2346	235.58	3	0	{"brand": "Nike"}	73	10155
2347	235.58	3	0	{"brand": "Nike"}	73	10156
2348	235.58	9	0	{"brand": "Nike"}	73	10157
2349	235.58	3	0	{"brand": "Nike"}	73	10158
2350	235.58	3	0	{"brand": "Nike"}	73	10159
2351	325.68	6	0	{"brand": "Nike"}	73	10168
2352	325.68	18	0	{"brand": "Nike"}	73	10169
2353	325.68	18	0	{"brand": "Nike"}	73	10170
2354	325.68	6	0	{"brand": "Nike"}	73	10171
2355	325.68	6	0	{"brand": "Nike"}	73	10172
2356	325.68	18	0	{"brand": "Nike"}	73	10173
2357	325.68	18	0	{"brand": "Nike"}	73	10174
2358	325.68	6	0	{"brand": "Nike"}	73	10175
2359	188.14	3	0	{"brand": "Nike"}	73	10228
2360	188.14	9	0	{"brand": "Nike"}	73	10229
2361	188.14	9	0	{"brand": "Nike"}	73	10230
2362	188.14	3	0	{"brand": "Nike"}	73	10231
2363	188.14	3	0	{"brand": "Nike"}	73	10232
2364	188.14	9	0	{"brand": "Nike"}	73	10233
2365	188.14	9	0	{"brand": "Nike"}	73	10234
2366	188.14	3	0	{"brand": "Nike"}	73	10235
2367	195.55	15	0	{"brand": "Nike"}	73	10330
2368	195.55	5	0	{"brand": "Nike"}	73	10331
2369	195.55	5	0	{"brand": "Nike"}	73	10332
2370	195.55	15	0	{"brand": "Nike"}	73	10333
2371	195.55	5	0	{"brand": "Nike"}	73	10334
2372	195.55	5	0	{"brand": "Nike"}	73	10335
2373	303.70	8	22	{"brand": "Uniqlo"}	74	10002
2374	303.70	24	22	{"brand": "Uniqlo"}	74	10003
2375	303.70	24	22	{"brand": "Uniqlo"}	74	10004
2376	303.70	8	22	{"brand": "Uniqlo"}	74	10005
2377	303.70	8	22	{"brand": "Uniqlo"}	74	10006
2378	303.70	24	22	{"brand": "Uniqlo"}	74	10007
2379	303.70	24	22	{"brand": "Uniqlo"}	74	10008
2380	303.70	8	22	{"brand": "Uniqlo"}	74	10009
2381	465.84	5	0	{"brand": "Uniqlo"}	74	10024
2382	465.84	5	0	{"brand": "Uniqlo"}	74	10025
2383	465.84	5	0	{"brand": "Uniqlo"}	74	10026
2384	465.84	5	0	{"brand": "Uniqlo"}	74	10027
2385	465.84	5	0	{"brand": "Uniqlo"}	74	10028
2386	465.84	5	0	{"brand": "Uniqlo"}	74	10029
2387	223.21	7	6	{"brand": "Uniqlo"}	74	10090
2388	223.21	7	6	{"brand": "Uniqlo"}	74	10091
2389	223.21	7	6	{"brand": "Uniqlo"}	74	10092
2390	223.21	7	6	{"brand": "Uniqlo"}	74	10093
2391	223.21	7	6	{"brand": "Uniqlo"}	74	10094
2392	223.21	7	6	{"brand": "Uniqlo"}	74	10095
2393	100.62	6	0	{"brand": "Uniqlo"}	74	10126
2394	100.62	6	0	{"brand": "Uniqlo"}	74	10127
2395	230.16	21	0	{"brand": "Uniqlo"}	74	10148
2396	230.16	7	0	{"brand": "Uniqlo"}	74	10149
2397	230.16	7	0	{"brand": "Uniqlo"}	74	10150
2398	230.16	21	0	{"brand": "Uniqlo"}	74	10151
2399	230.16	7	0	{"brand": "Uniqlo"}	74	10152
2400	230.16	7	0	{"brand": "Uniqlo"}	74	10153
2401	301.21	8	0	{"brand": "Zara"}	75	10250
2402	301.21	8	0	{"brand": "Zara"}	75	10251
2403	301.21	8	0	{"brand": "Zara"}	75	10252
2404	301.21	8	0	{"brand": "Zara"}	75	10253
2405	301.21	8	0	{"brand": "Zara"}	75	10254
2406	301.21	8	0	{"brand": "Zara"}	75	10255
2407	307.44	2	39	{"brand": "Zara"}	75	10360
2408	307.44	2	39	{"brand": "Zara"}	75	10361
2409	307.44	2	39	{"brand": "Zara"}	75	10362
2410	307.44	2	39	{"brand": "Zara"}	75	10363
2411	307.44	2	39	{"brand": "Zara"}	75	10364
2412	307.44	2	39	{"brand": "Zara"}	75	10365
2413	154.56	2	0	{"brand": "Zara"}	75	10396
2414	154.56	2	0	{"brand": "Zara"}	75	10397
2415	189.61	7	24	{"brand": "Zara"}	75	10480
2416	189.61	7	24	{"brand": "Zara"}	75	10481
2417	189.61	7	24	{"brand": "Zara"}	75	10482
2418	189.61	7	24	{"brand": "Zara"}	75	10483
2419	189.61	7	24	{"brand": "Zara"}	75	10484
2420	189.61	7	24	{"brand": "Zara"}	75	10485
2421	307.32	3	0	{"brand": "Zara"}	75	10502
2422	307.32	9	0	{"brand": "Zara"}	75	10503
2423	307.32	9	0	{"brand": "Zara"}	75	10504
2424	307.32	3	0	{"brand": "Zara"}	75	10505
2425	307.32	3	0	{"brand": "Zara"}	75	10506
2426	307.32	9	0	{"brand": "Zara"}	75	10507
2427	307.32	9	0	{"brand": "Zara"}	75	10508
2428	307.32	3	0	{"brand": "Zara"}	75	10509
2429	325.12	3	12	{"brand": "Gap"}	76	10018
2430	325.12	3	12	{"brand": "Gap"}	76	10019
2431	325.12	3	12	{"brand": "Gap"}	76	10020
2432	325.12	3	12	{"brand": "Gap"}	76	10021
2433	325.12	3	12	{"brand": "Gap"}	76	10022
2434	325.12	3	12	{"brand": "Gap"}	76	10023
2435	403.31	6	0	{"brand": "Gap"}	76	10074
2436	403.31	18	0	{"brand": "Gap"}	76	10075
2437	403.31	18	0	{"brand": "Gap"}	76	10076
2438	403.31	6	0	{"brand": "Gap"}	76	10077
2439	403.31	6	0	{"brand": "Gap"}	76	10078
2440	403.31	18	0	{"brand": "Gap"}	76	10079
2441	403.31	18	0	{"brand": "Gap"}	76	10080
2442	403.31	6	0	{"brand": "Gap"}	76	10081
2443	163.11	2	0	{"brand": "Gap"}	76	10134
2444	163.11	6	0	{"brand": "Gap"}	76	10135
2445	163.11	6	0	{"brand": "Gap"}	76	10136
2446	163.11	2	0	{"brand": "Gap"}	76	10137
2447	163.11	2	0	{"brand": "Gap"}	76	10138
2448	163.11	6	0	{"brand": "Gap"}	76	10139
2449	163.11	6	0	{"brand": "Gap"}	76	10140
2450	163.11	2	0	{"brand": "Gap"}	76	10141
2451	312.99	3	0	{"brand": "Gap"}	76	10310
2452	312.99	3	0	{"brand": "Gap"}	76	10311
2453	95.00	7	0	{"brand": "Gap"}	76	10414
2454	95.00	7	0	{"brand": "Gap"}	76	10415
2455	303.70	5	36	{"brand": "Uniqlo"}	77	10002
2456	303.70	15	36	{"brand": "Uniqlo"}	77	10003
2457	303.70	15	36	{"brand": "Uniqlo"}	77	10004
2458	303.70	5	36	{"brand": "Uniqlo"}	77	10005
2459	303.70	5	36	{"brand": "Uniqlo"}	77	10006
2460	303.70	15	36	{"brand": "Uniqlo"}	77	10007
2461	303.70	15	36	{"brand": "Uniqlo"}	77	10008
2462	303.70	5	36	{"brand": "Uniqlo"}	77	10009
2463	465.84	7	0	{"brand": "Uniqlo"}	77	10024
2464	465.84	7	0	{"brand": "Uniqlo"}	77	10025
2465	465.84	7	0	{"brand": "Uniqlo"}	77	10026
2466	465.84	7	0	{"brand": "Uniqlo"}	77	10027
2467	465.84	7	0	{"brand": "Uniqlo"}	77	10028
2468	465.84	7	0	{"brand": "Uniqlo"}	77	10029
2469	223.21	8	0	{"brand": "Uniqlo"}	77	10090
2470	223.21	8	0	{"brand": "Uniqlo"}	77	10091
2471	223.21	8	0	{"brand": "Uniqlo"}	77	10092
2472	223.21	8	0	{"brand": "Uniqlo"}	77	10093
2473	223.21	8	0	{"brand": "Uniqlo"}	77	10094
2474	223.21	8	0	{"brand": "Uniqlo"}	77	10095
2475	100.62	8	0	{"brand": "Uniqlo"}	77	10126
2476	100.62	8	0	{"brand": "Uniqlo"}	77	10127
2477	230.16	9	5	{"brand": "Uniqlo"}	77	10148
2478	230.16	3	5	{"brand": "Uniqlo"}	77	10149
2479	230.16	3	5	{"brand": "Uniqlo"}	77	10150
2480	230.16	9	5	{"brand": "Uniqlo"}	77	10151
2481	230.16	3	5	{"brand": "Uniqlo"}	77	10152
2482	230.16	3	5	{"brand": "Uniqlo"}	77	10153
2483	151.67	2	0	{"brand": "Levi s"}	78	10000
2484	151.67	2	0	{"brand": "Levi s"}	78	10001
2485	198.17	2	10	{"brand": "Levi s"}	78	10060
2486	198.17	6	10	{"brand": "Levi s"}	78	10061
2487	198.17	6	10	{"brand": "Levi s"}	78	10062
2488	198.17	2	10	{"brand": "Levi s"}	78	10063
2489	198.17	2	10	{"brand": "Levi s"}	78	10064
2490	198.17	6	10	{"brand": "Levi s"}	78	10065
2491	198.17	6	10	{"brand": "Levi s"}	78	10066
2492	198.17	2	10	{"brand": "Levi s"}	78	10067
2493	245.64	6	10	{"brand": "Levi s"}	78	10096
2494	245.64	18	10	{"brand": "Levi s"}	78	10097
2495	245.64	18	10	{"brand": "Levi s"}	78	10098
2496	245.64	6	10	{"brand": "Levi s"}	78	10099
2497	245.64	6	10	{"brand": "Levi s"}	78	10100
2498	245.64	18	10	{"brand": "Levi s"}	78	10101
2499	245.64	18	10	{"brand": "Levi s"}	78	10102
2500	245.64	6	10	{"brand": "Levi s"}	78	10103
2501	154.98	3	0	{"brand": "Levi s"}	78	10104
2502	154.98	9	0	{"brand": "Levi s"}	78	10105
2503	154.98	9	0	{"brand": "Levi s"}	78	10106
2504	154.98	3	0	{"brand": "Levi s"}	78	10107
2505	154.98	3	0	{"brand": "Levi s"}	78	10108
2506	154.98	9	0	{"brand": "Levi s"}	78	10109
2507	154.98	9	0	{"brand": "Levi s"}	78	10110
2508	154.98	3	0	{"brand": "Levi s"}	78	10111
2509	149.69	2	0	{"brand": "Levi s"}	78	10128
2510	149.69	2	0	{"brand": "Levi s"}	78	10129
2511	149.69	2	0	{"brand": "Levi s"}	78	10130
2512	149.69	2	0	{"brand": "Levi s"}	78	10131
2513	149.69	2	0	{"brand": "Levi s"}	78	10132
2514	149.69	2	0	{"brand": "Levi s"}	78	10133
2515	40.97	3	9	{"brand": "Gucci"}	79	10192
2516	40.97	9	9	{"brand": "Gucci"}	79	10193
2517	40.97	9	9	{"brand": "Gucci"}	79	10194
2518	40.97	3	9	{"brand": "Gucci"}	79	10195
2519	40.97	3	9	{"brand": "Gucci"}	79	10196
2520	40.97	9	9	{"brand": "Gucci"}	79	10197
2521	40.97	9	9	{"brand": "Gucci"}	79	10198
2522	40.97	3	9	{"brand": "Gucci"}	79	10199
2523	144.22	7	0	{"brand": "Gucci"}	79	10200
2524	144.22	7	0	{"brand": "Gucci"}	79	10201
2525	144.22	7	0	{"brand": "Gucci"}	79	10202
2526	144.22	7	0	{"brand": "Gucci"}	79	10203
2527	144.22	7	0	{"brand": "Gucci"}	79	10204
2528	144.22	7	0	{"brand": "Gucci"}	79	10205
2529	114.66	8	0	{"brand": "Gucci"}	79	10220
2530	114.66	24	0	{"brand": "Gucci"}	79	10221
2531	114.66	24	0	{"brand": "Gucci"}	79	10222
2532	114.66	8	0	{"brand": "Gucci"}	79	10223
2533	114.66	8	0	{"brand": "Gucci"}	79	10224
2534	114.66	24	0	{"brand": "Gucci"}	79	10225
2535	114.66	24	0	{"brand": "Gucci"}	79	10226
2536	114.66	8	0	{"brand": "Gucci"}	79	10227
2537	180.30	8	0	{"brand": "Gucci"}	79	10454
2538	180.30	24	0	{"brand": "Gucci"}	79	10455
2539	180.30	24	0	{"brand": "Gucci"}	79	10456
2540	180.30	8	0	{"brand": "Gucci"}	79	10457
2541	180.30	8	0	{"brand": "Gucci"}	79	10458
2542	180.30	24	0	{"brand": "Gucci"}	79	10459
2543	180.30	24	0	{"brand": "Gucci"}	79	10460
2544	180.30	8	0	{"brand": "Gucci"}	79	10461
2545	307.41	2	0	{"brand": "Gucci"}	79	10594
2546	307.41	6	0	{"brand": "Gucci"}	79	10595
2547	307.41	6	0	{"brand": "Gucci"}	79	10596
2548	307.41	2	0	{"brand": "Gucci"}	79	10597
2549	307.41	2	0	{"brand": "Gucci"}	79	10598
2550	307.41	6	0	{"brand": "Gucci"}	79	10599
2551	307.41	6	0	{"brand": "Gucci"}	79	10600
2552	307.41	2	0	{"brand": "Gucci"}	79	10601
2553	40.97	3	0	{"brand": "Gucci"}	80	10192
2554	40.97	9	0	{"brand": "Gucci"}	80	10193
2555	40.97	9	0	{"brand": "Gucci"}	80	10194
2556	40.97	3	0	{"brand": "Gucci"}	80	10195
2557	40.97	3	0	{"brand": "Gucci"}	80	10196
2558	40.97	9	0	{"brand": "Gucci"}	80	10197
2559	40.97	9	0	{"brand": "Gucci"}	80	10198
2560	40.97	3	0	{"brand": "Gucci"}	80	10199
2561	144.22	7	0	{"brand": "Gucci"}	80	10200
2562	144.22	7	0	{"brand": "Gucci"}	80	10201
2563	144.22	7	0	{"brand": "Gucci"}	80	10202
2564	144.22	7	0	{"brand": "Gucci"}	80	10203
2565	144.22	7	0	{"brand": "Gucci"}	80	10204
2566	144.22	7	0	{"brand": "Gucci"}	80	10205
2567	114.66	4	0	{"brand": "Gucci"}	80	10220
2568	114.66	12	0	{"brand": "Gucci"}	80	10221
2569	114.66	12	0	{"brand": "Gucci"}	80	10222
2570	114.66	4	0	{"brand": "Gucci"}	80	10223
2571	114.66	4	0	{"brand": "Gucci"}	80	10224
2572	114.66	12	0	{"brand": "Gucci"}	80	10225
2573	114.66	12	0	{"brand": "Gucci"}	80	10226
2574	114.66	4	0	{"brand": "Gucci"}	80	10227
2575	180.30	7	0	{"brand": "Gucci"}	80	10454
2576	180.30	21	0	{"brand": "Gucci"}	80	10455
2577	180.30	21	0	{"brand": "Gucci"}	80	10456
2578	180.30	7	0	{"brand": "Gucci"}	80	10457
2579	180.30	7	0	{"brand": "Gucci"}	80	10458
2580	180.30	21	0	{"brand": "Gucci"}	80	10459
2581	180.30	21	0	{"brand": "Gucci"}	80	10460
2582	180.30	7	0	{"brand": "Gucci"}	80	10461
2583	307.41	3	13	{"brand": "Gucci"}	80	10594
2584	307.41	9	13	{"brand": "Gucci"}	80	10595
2585	307.41	9	13	{"brand": "Gucci"}	80	10596
2586	307.41	3	13	{"brand": "Gucci"}	80	10597
2587	307.41	3	13	{"brand": "Gucci"}	80	10598
2588	307.41	9	13	{"brand": "Gucci"}	80	10599
2589	307.41	9	13	{"brand": "Gucci"}	80	10600
2590	307.41	3	13	{"brand": "Gucci"}	80	10601
2591	444.22	6	0	{"brand": "Prada"}	81	10030
2592	444.22	18	0	{"brand": "Prada"}	81	10031
2593	444.22	18	0	{"brand": "Prada"}	81	10032
2594	444.22	6	0	{"brand": "Prada"}	81	10033
2595	444.22	6	0	{"brand": "Prada"}	81	10034
2596	444.22	18	0	{"brand": "Prada"}	81	10035
2597	444.22	18	0	{"brand": "Prada"}	81	10036
2598	444.22	6	0	{"brand": "Prada"}	81	10037
2599	298.12	3	0	{"brand": "Prada"}	81	10184
2600	298.12	9	0	{"brand": "Prada"}	81	10185
2601	298.12	9	0	{"brand": "Prada"}	81	10186
2602	298.12	3	0	{"brand": "Prada"}	81	10187
2603	298.12	3	0	{"brand": "Prada"}	81	10188
2604	298.12	9	0	{"brand": "Prada"}	81	10189
2605	298.12	9	0	{"brand": "Prada"}	81	10190
2606	298.12	3	0	{"brand": "Prada"}	81	10191
2607	433.68	3	0	{"brand": "Prada"}	81	10214
2608	433.68	3	0	{"brand": "Prada"}	81	10215
2609	433.68	3	0	{"brand": "Prada"}	81	10216
2610	433.68	3	0	{"brand": "Prada"}	81	10217
2611	433.68	3	0	{"brand": "Prada"}	81	10218
2612	433.68	3	0	{"brand": "Prada"}	81	10219
2613	275.97	8	0	{"brand": "Prada"}	81	10256
2614	275.97	24	0	{"brand": "Prada"}	81	10257
2615	275.97	24	0	{"brand": "Prada"}	81	10258
2616	275.97	8	0	{"brand": "Prada"}	81	10259
2617	275.97	8	0	{"brand": "Prada"}	81	10260
2618	275.97	24	0	{"brand": "Prada"}	81	10261
2619	275.97	24	0	{"brand": "Prada"}	81	10262
2620	275.97	8	0	{"brand": "Prada"}	81	10263
2621	423.33	3	0	{"brand": "Prada"}	81	10272
2622	423.33	9	0	{"brand": "Prada"}	81	10273
2623	423.33	9	0	{"brand": "Prada"}	81	10274
2624	423.33	3	0	{"brand": "Prada"}	81	10275
2625	423.33	3	0	{"brand": "Prada"}	81	10276
2626	423.33	9	0	{"brand": "Prada"}	81	10277
2627	423.33	9	0	{"brand": "Prada"}	81	10278
2628	423.33	3	0	{"brand": "Prada"}	81	10279
2629	325.12	5	27	{"brand": "Gap"}	82	10018
2630	325.12	5	27	{"brand": "Gap"}	82	10019
2631	325.12	5	27	{"brand": "Gap"}	82	10020
2632	325.12	5	27	{"brand": "Gap"}	82	10021
2633	325.12	5	27	{"brand": "Gap"}	82	10022
2634	325.12	5	27	{"brand": "Gap"}	82	10023
2635	403.31	8	0	{"brand": "Gap"}	82	10074
2636	403.31	24	0	{"brand": "Gap"}	82	10075
2637	403.31	24	0	{"brand": "Gap"}	82	10076
2638	403.31	8	0	{"brand": "Gap"}	82	10077
2639	403.31	8	0	{"brand": "Gap"}	82	10078
2640	403.31	24	0	{"brand": "Gap"}	82	10079
2641	403.31	24	0	{"brand": "Gap"}	82	10080
2642	403.31	8	0	{"brand": "Gap"}	82	10081
2643	163.11	5	7	{"brand": "Gap"}	82	10134
2644	163.11	15	7	{"brand": "Gap"}	82	10135
2645	163.11	15	7	{"brand": "Gap"}	82	10136
2646	163.11	5	7	{"brand": "Gap"}	82	10137
2647	163.11	5	7	{"brand": "Gap"}	82	10138
2648	163.11	15	7	{"brand": "Gap"}	82	10139
2649	163.11	15	7	{"brand": "Gap"}	82	10140
2650	163.11	5	7	{"brand": "Gap"}	82	10141
2651	312.99	4	9	{"brand": "Gap"}	82	10310
2652	312.99	4	9	{"brand": "Gap"}	82	10311
2653	95.00	7	7	{"brand": "Gap"}	82	10414
2654	95.00	7	7	{"brand": "Gap"}	82	10415
2655	325.12	8	0	{"brand": "Gap"}	83	10018
2656	325.12	8	0	{"brand": "Gap"}	83	10019
2657	325.12	8	0	{"brand": "Gap"}	83	10020
2658	325.12	8	0	{"brand": "Gap"}	83	10021
2659	325.12	8	0	{"brand": "Gap"}	83	10022
2660	325.12	8	0	{"brand": "Gap"}	83	10023
2661	403.31	3	0	{"brand": "Gap"}	83	10074
2662	403.31	9	0	{"brand": "Gap"}	83	10075
2663	403.31	9	0	{"brand": "Gap"}	83	10076
2664	403.31	3	0	{"brand": "Gap"}	83	10077
2665	403.31	3	0	{"brand": "Gap"}	83	10078
2666	403.31	9	0	{"brand": "Gap"}	83	10079
2667	403.31	9	0	{"brand": "Gap"}	83	10080
2668	403.31	3	0	{"brand": "Gap"}	83	10081
2669	163.11	3	0	{"brand": "Gap"}	83	10134
2670	163.11	9	0	{"brand": "Gap"}	83	10135
2671	163.11	9	0	{"brand": "Gap"}	83	10136
2672	163.11	3	0	{"brand": "Gap"}	83	10137
2673	163.11	3	0	{"brand": "Gap"}	83	10138
2674	163.11	9	0	{"brand": "Gap"}	83	10139
2675	163.11	9	0	{"brand": "Gap"}	83	10140
2676	163.11	3	0	{"brand": "Gap"}	83	10141
2677	312.99	2	5	{"brand": "Gap"}	83	10310
2678	312.99	2	5	{"brand": "Gap"}	83	10311
2679	95.00	3	6	{"brand": "Gap"}	83	10414
2680	95.00	3	6	{"brand": "Gap"}	83	10415
2681	292.99	3	0	{"brand": "Adidas"}	84	10068
2682	292.99	3	0	{"brand": "Adidas"}	84	10069
2683	292.99	3	0	{"brand": "Adidas"}	84	10070
2684	292.99	3	0	{"brand": "Adidas"}	84	10071
2685	292.99	3	0	{"brand": "Adidas"}	84	10072
2686	292.99	3	0	{"brand": "Adidas"}	84	10073
2687	431.66	3	0	{"brand": "Adidas"}	84	10112
2688	431.66	3	0	{"brand": "Adidas"}	84	10113
2689	431.66	3	0	{"brand": "Adidas"}	84	10114
2690	431.66	3	0	{"brand": "Adidas"}	84	10115
2691	431.66	3	0	{"brand": "Adidas"}	84	10116
2692	431.66	3	0	{"brand": "Adidas"}	84	10117
2693	405.32	3	0	{"brand": "Adidas"}	84	10160
2694	405.32	9	0	{"brand": "Adidas"}	84	10161
2695	405.32	9	0	{"brand": "Adidas"}	84	10162
2696	405.32	3	0	{"brand": "Adidas"}	84	10163
2697	405.32	3	0	{"brand": "Adidas"}	84	10164
2698	405.32	9	0	{"brand": "Adidas"}	84	10165
2699	405.32	9	0	{"brand": "Adidas"}	84	10166
2700	405.32	3	0	{"brand": "Adidas"}	84	10167
2701	276.94	3	0	{"brand": "Adidas"}	84	10286
2702	276.94	9	0	{"brand": "Adidas"}	84	10287
2703	276.94	9	0	{"brand": "Adidas"}	84	10288
2704	276.94	3	0	{"brand": "Adidas"}	84	10289
2705	276.94	3	0	{"brand": "Adidas"}	84	10290
2706	276.94	9	0	{"brand": "Adidas"}	84	10291
2707	276.94	9	0	{"brand": "Adidas"}	84	10292
2708	276.94	3	0	{"brand": "Adidas"}	84	10293
2709	298.66	8	0	{"brand": "Adidas"}	84	10294
2710	298.66	24	0	{"brand": "Adidas"}	84	10295
2711	298.66	24	0	{"brand": "Adidas"}	84	10296
2712	298.66	8	0	{"brand": "Adidas"}	84	10297
2713	298.66	8	0	{"brand": "Adidas"}	84	10298
2714	298.66	24	0	{"brand": "Adidas"}	84	10299
2715	298.66	24	0	{"brand": "Adidas"}	84	10300
2716	298.66	8	0	{"brand": "Adidas"}	84	10301
2717	69.51	7	0	{"brand": "H&M"}	85	10010
2718	69.51	21	0	{"brand": "H&M"}	85	10011
2719	69.51	21	0	{"brand": "H&M"}	85	10012
2720	69.51	7	0	{"brand": "H&M"}	85	10013
2721	69.51	7	0	{"brand": "H&M"}	85	10014
2722	69.51	21	0	{"brand": "H&M"}	85	10015
2723	69.51	21	0	{"brand": "H&M"}	85	10016
2724	69.51	7	0	{"brand": "H&M"}	85	10017
2725	458.84	2	0	{"brand": "H&M"}	85	10046
2726	458.84	2	0	{"brand": "H&M"}	85	10047
2727	458.84	2	0	{"brand": "H&M"}	85	10048
2728	458.84	2	0	{"brand": "H&M"}	85	10049
2729	458.84	2	0	{"brand": "H&M"}	85	10050
2730	458.84	2	0	{"brand": "H&M"}	85	10051
2731	341.49	6	23	{"brand": "H&M"}	85	10118
2732	341.49	18	23	{"brand": "H&M"}	85	10119
2733	341.49	18	23	{"brand": "H&M"}	85	10120
2734	341.49	6	23	{"brand": "H&M"}	85	10121
2735	341.49	6	23	{"brand": "H&M"}	85	10122
2736	341.49	18	23	{"brand": "H&M"}	85	10123
2737	341.49	18	23	{"brand": "H&M"}	85	10124
2738	341.49	6	23	{"brand": "H&M"}	85	10125
2739	62.10	4	13	{"brand": "H&M"}	85	10142
2740	62.10	4	13	{"brand": "H&M"}	85	10143
2741	62.10	4	13	{"brand": "H&M"}	85	10144
2742	62.10	4	13	{"brand": "H&M"}	85	10145
2743	62.10	4	13	{"brand": "H&M"}	85	10146
2744	62.10	4	13	{"brand": "H&M"}	85	10147
2745	338.07	5	0	{"brand": "H&M"}	85	10206
2746	338.07	15	0	{"brand": "H&M"}	85	10207
2747	338.07	15	0	{"brand": "H&M"}	85	10208
2748	338.07	5	0	{"brand": "H&M"}	85	10209
2749	338.07	5	0	{"brand": "H&M"}	85	10210
2750	338.07	15	0	{"brand": "H&M"}	85	10211
2751	338.07	15	0	{"brand": "H&M"}	85	10212
2752	338.07	5	0	{"brand": "H&M"}	85	10213
2753	151.67	2	0	{"brand": "Levi s"}	86	10000
2754	151.67	2	0	{"brand": "Levi s"}	86	10001
2755	198.17	7	5	{"brand": "Levi s"}	86	10060
2756	198.17	21	5	{"brand": "Levi s"}	86	10061
2757	198.17	21	5	{"brand": "Levi s"}	86	10062
2758	198.17	7	5	{"brand": "Levi s"}	86	10063
2759	198.17	7	5	{"brand": "Levi s"}	86	10064
2760	198.17	21	5	{"brand": "Levi s"}	86	10065
2761	198.17	21	5	{"brand": "Levi s"}	86	10066
2762	198.17	7	5	{"brand": "Levi s"}	86	10067
2763	245.64	8	0	{"brand": "Levi s"}	86	10096
2764	245.64	24	0	{"brand": "Levi s"}	86	10097
2765	245.64	24	0	{"brand": "Levi s"}	86	10098
2766	245.64	8	0	{"brand": "Levi s"}	86	10099
2767	245.64	8	0	{"brand": "Levi s"}	86	10100
2768	245.64	24	0	{"brand": "Levi s"}	86	10101
2769	245.64	24	0	{"brand": "Levi s"}	86	10102
2770	245.64	8	0	{"brand": "Levi s"}	86	10103
2771	154.98	5	0	{"brand": "Levi s"}	86	10104
2772	154.98	15	0	{"brand": "Levi s"}	86	10105
2773	154.98	15	0	{"brand": "Levi s"}	86	10106
2774	154.98	5	0	{"brand": "Levi s"}	86	10107
2775	154.98	5	0	{"brand": "Levi s"}	86	10108
2776	154.98	15	0	{"brand": "Levi s"}	86	10109
2777	154.98	15	0	{"brand": "Levi s"}	86	10110
2778	154.98	5	0	{"brand": "Levi s"}	86	10111
2779	149.69	3	0	{"brand": "Levi s"}	86	10128
2780	149.69	3	0	{"brand": "Levi s"}	86	10129
2781	149.69	3	0	{"brand": "Levi s"}	86	10130
2782	149.69	3	0	{"brand": "Levi s"}	86	10131
2783	149.69	3	0	{"brand": "Levi s"}	86	10132
2784	149.69	3	0	{"brand": "Levi s"}	86	10133
2785	65.55	3	0	{"brand": "Diesel"}	87	10038
2786	65.55	9	0	{"brand": "Diesel"}	87	10039
2787	65.55	9	0	{"brand": "Diesel"}	87	10040
2788	65.55	3	0	{"brand": "Diesel"}	87	10041
2789	65.55	3	0	{"brand": "Diesel"}	87	10042
2790	65.55	9	0	{"brand": "Diesel"}	87	10043
2791	65.55	9	0	{"brand": "Diesel"}	87	10044
2792	65.55	3	0	{"brand": "Diesel"}	87	10045
2793	30.20	3	0	{"brand": "Diesel"}	87	10052
2794	30.20	9	0	{"brand": "Diesel"}	87	10053
2795	30.20	9	0	{"brand": "Diesel"}	87	10054
2796	30.20	3	0	{"brand": "Diesel"}	87	10055
2797	30.20	3	0	{"brand": "Diesel"}	87	10056
2798	30.20	9	0	{"brand": "Diesel"}	87	10057
2799	30.20	9	0	{"brand": "Diesel"}	87	10058
2800	30.20	3	0	{"brand": "Diesel"}	87	10059
2801	283.79	6	0	{"brand": "Diesel"}	87	10176
2802	283.79	2	0	{"brand": "Diesel"}	87	10177
2803	283.79	2	0	{"brand": "Diesel"}	87	10178
2804	283.79	6	0	{"brand": "Diesel"}	87	10179
2805	283.79	2	0	{"brand": "Diesel"}	87	10180
2806	283.79	2	0	{"brand": "Diesel"}	87	10181
2807	40.62	2	0	{"brand": "Diesel"}	87	10236
2808	40.62	6	0	{"brand": "Diesel"}	87	10237
2809	40.62	6	0	{"brand": "Diesel"}	87	10238
2810	40.62	2	0	{"brand": "Diesel"}	87	10239
2811	40.62	2	0	{"brand": "Diesel"}	87	10240
2812	40.62	6	0	{"brand": "Diesel"}	87	10241
2813	40.62	6	0	{"brand": "Diesel"}	87	10242
2814	40.62	2	0	{"brand": "Diesel"}	87	10243
2815	360.34	4	0	{"brand": "Diesel"}	87	10264
2816	360.34	12	0	{"brand": "Diesel"}	87	10265
2817	360.34	12	0	{"brand": "Diesel"}	87	10266
2818	360.34	4	0	{"brand": "Diesel"}	87	10267
2819	360.34	4	0	{"brand": "Diesel"}	87	10268
2820	360.34	12	0	{"brand": "Diesel"}	87	10269
2821	360.34	12	0	{"brand": "Diesel"}	87	10270
2822	360.34	4	0	{"brand": "Diesel"}	87	10271
2823	292.99	7	40	{"brand": "Adidas"}	88	10068
2824	292.99	7	40	{"brand": "Adidas"}	88	10069
2825	292.99	7	40	{"brand": "Adidas"}	88	10070
2826	292.99	7	40	{"brand": "Adidas"}	88	10071
2827	292.99	7	40	{"brand": "Adidas"}	88	10072
2828	292.99	7	40	{"brand": "Adidas"}	88	10073
2829	431.66	7	6	{"brand": "Adidas"}	88	10112
2830	431.66	7	6	{"brand": "Adidas"}	88	10113
2831	431.66	7	6	{"brand": "Adidas"}	88	10114
2832	431.66	7	6	{"brand": "Adidas"}	88	10115
2833	431.66	7	6	{"brand": "Adidas"}	88	10116
2834	431.66	7	6	{"brand": "Adidas"}	88	10117
2835	405.32	8	0	{"brand": "Adidas"}	88	10160
2836	405.32	24	0	{"brand": "Adidas"}	88	10161
2837	405.32	24	0	{"brand": "Adidas"}	88	10162
2838	405.32	8	0	{"brand": "Adidas"}	88	10163
2839	405.32	8	0	{"brand": "Adidas"}	88	10164
2840	405.32	24	0	{"brand": "Adidas"}	88	10165
2841	405.32	24	0	{"brand": "Adidas"}	88	10166
2842	405.32	8	0	{"brand": "Adidas"}	88	10167
2843	276.94	6	0	{"brand": "Adidas"}	88	10286
2844	276.94	18	0	{"brand": "Adidas"}	88	10287
2845	276.94	18	0	{"brand": "Adidas"}	88	10288
2846	276.94	6	0	{"brand": "Adidas"}	88	10289
2847	276.94	6	0	{"brand": "Adidas"}	88	10290
2848	276.94	18	0	{"brand": "Adidas"}	88	10291
2849	276.94	18	0	{"brand": "Adidas"}	88	10292
2850	276.94	6	0	{"brand": "Adidas"}	88	10293
2851	298.66	2	0	{"brand": "Adidas"}	88	10294
2852	298.66	6	0	{"brand": "Adidas"}	88	10295
2853	298.66	6	0	{"brand": "Adidas"}	88	10296
2854	298.66	2	0	{"brand": "Adidas"}	88	10297
2855	298.66	2	0	{"brand": "Adidas"}	88	10298
2856	298.66	6	0	{"brand": "Adidas"}	88	10299
2857	298.66	6	0	{"brand": "Adidas"}	88	10300
2858	298.66	2	0	{"brand": "Adidas"}	88	10301
2859	40.97	5	0	{"brand": "Gucci"}	89	10192
2860	40.97	15	0	{"brand": "Gucci"}	89	10193
2861	40.97	15	0	{"brand": "Gucci"}	89	10194
2862	40.97	5	0	{"brand": "Gucci"}	89	10195
2863	40.97	5	0	{"brand": "Gucci"}	89	10196
2864	40.97	15	0	{"brand": "Gucci"}	89	10197
2865	40.97	15	0	{"brand": "Gucci"}	89	10198
2866	40.97	5	0	{"brand": "Gucci"}	89	10199
2867	144.22	2	0	{"brand": "Gucci"}	89	10200
2868	144.22	2	0	{"brand": "Gucci"}	89	10201
2869	144.22	2	0	{"brand": "Gucci"}	89	10202
2870	144.22	2	0	{"brand": "Gucci"}	89	10203
2871	144.22	2	0	{"brand": "Gucci"}	89	10204
2872	144.22	2	0	{"brand": "Gucci"}	89	10205
2873	114.66	8	13	{"brand": "Gucci"}	89	10220
2874	114.66	24	13	{"brand": "Gucci"}	89	10221
2875	114.66	24	13	{"brand": "Gucci"}	89	10222
2876	114.66	8	13	{"brand": "Gucci"}	89	10223
2877	114.66	8	13	{"brand": "Gucci"}	89	10224
2878	114.66	24	13	{"brand": "Gucci"}	89	10225
2879	114.66	24	13	{"brand": "Gucci"}	89	10226
2880	114.66	8	13	{"brand": "Gucci"}	89	10227
2881	180.30	4	0	{"brand": "Gucci"}	89	10454
2882	180.30	12	0	{"brand": "Gucci"}	89	10455
2883	180.30	12	0	{"brand": "Gucci"}	89	10456
2884	180.30	4	0	{"brand": "Gucci"}	89	10457
2885	180.30	4	0	{"brand": "Gucci"}	89	10458
2886	180.30	12	0	{"brand": "Gucci"}	89	10459
2887	180.30	12	0	{"brand": "Gucci"}	89	10460
2888	180.30	4	0	{"brand": "Gucci"}	89	10461
2889	307.41	2	0	{"brand": "Gucci"}	89	10594
2890	307.41	6	0	{"brand": "Gucci"}	89	10595
2891	307.41	6	0	{"brand": "Gucci"}	89	10596
2892	307.41	2	0	{"brand": "Gucci"}	89	10597
2893	307.41	2	0	{"brand": "Gucci"}	89	10598
2894	307.41	6	0	{"brand": "Gucci"}	89	10599
2895	307.41	6	0	{"brand": "Gucci"}	89	10600
2896	307.41	2	0	{"brand": "Gucci"}	89	10601
2897	292.99	6	13	{"brand": "Adidas"}	90	10068
2898	292.99	6	13	{"brand": "Adidas"}	90	10069
2899	292.99	6	13	{"brand": "Adidas"}	90	10070
2900	292.99	6	13	{"brand": "Adidas"}	90	10071
2901	292.99	6	13	{"brand": "Adidas"}	90	10072
2902	292.99	6	13	{"brand": "Adidas"}	90	10073
2903	431.66	5	15	{"brand": "Adidas"}	90	10112
2904	431.66	5	15	{"brand": "Adidas"}	90	10113
2905	431.66	5	15	{"brand": "Adidas"}	90	10114
2906	431.66	5	15	{"brand": "Adidas"}	90	10115
2907	431.66	5	15	{"brand": "Adidas"}	90	10116
2908	431.66	5	15	{"brand": "Adidas"}	90	10117
2909	405.32	3	0	{"brand": "Adidas"}	90	10160
2910	405.32	9	0	{"brand": "Adidas"}	90	10161
2911	405.32	9	0	{"brand": "Adidas"}	90	10162
2912	405.32	3	0	{"brand": "Adidas"}	90	10163
2913	405.32	3	0	{"brand": "Adidas"}	90	10164
2914	405.32	9	0	{"brand": "Adidas"}	90	10165
2915	405.32	9	0	{"brand": "Adidas"}	90	10166
2916	405.32	3	0	{"brand": "Adidas"}	90	10167
2917	276.94	5	0	{"brand": "Adidas"}	90	10286
2918	276.94	15	0	{"brand": "Adidas"}	90	10287
2919	276.94	15	0	{"brand": "Adidas"}	90	10288
2920	276.94	5	0	{"brand": "Adidas"}	90	10289
2921	276.94	5	0	{"brand": "Adidas"}	90	10290
2922	276.94	15	0	{"brand": "Adidas"}	90	10291
2923	276.94	15	0	{"brand": "Adidas"}	90	10292
2924	276.94	5	0	{"brand": "Adidas"}	90	10293
2925	298.66	3	22	{"brand": "Adidas"}	90	10294
2926	298.66	9	22	{"brand": "Adidas"}	90	10295
2927	298.66	9	22	{"brand": "Adidas"}	90	10296
2928	298.66	3	22	{"brand": "Adidas"}	90	10297
2929	298.66	3	22	{"brand": "Adidas"}	90	10298
2930	298.66	9	22	{"brand": "Adidas"}	90	10299
2931	298.66	9	22	{"brand": "Adidas"}	90	10300
2932	298.66	3	22	{"brand": "Adidas"}	90	10301
2933	151.67	5	0	{"brand": "Levi s"}	91	10000
2934	151.67	5	0	{"brand": "Levi s"}	91	10001
2935	198.17	8	23	{"brand": "Levi s"}	91	10060
2936	198.17	24	23	{"brand": "Levi s"}	91	10061
2937	198.17	24	23	{"brand": "Levi s"}	91	10062
2938	198.17	8	23	{"brand": "Levi s"}	91	10063
2939	198.17	8	23	{"brand": "Levi s"}	91	10064
2940	198.17	24	23	{"brand": "Levi s"}	91	10065
2941	198.17	24	23	{"brand": "Levi s"}	91	10066
2942	198.17	8	23	{"brand": "Levi s"}	91	10067
2943	245.64	6	0	{"brand": "Levi s"}	91	10096
2944	245.64	18	0	{"brand": "Levi s"}	91	10097
2945	245.64	18	0	{"brand": "Levi s"}	91	10098
2946	245.64	6	0	{"brand": "Levi s"}	91	10099
2947	245.64	6	0	{"brand": "Levi s"}	91	10100
2948	245.64	18	0	{"brand": "Levi s"}	91	10101
2949	245.64	18	0	{"brand": "Levi s"}	91	10102
2950	245.64	6	0	{"brand": "Levi s"}	91	10103
2951	154.98	2	11	{"brand": "Levi s"}	91	10104
2952	154.98	6	11	{"brand": "Levi s"}	91	10105
2953	154.98	6	11	{"brand": "Levi s"}	91	10106
2954	154.98	2	11	{"brand": "Levi s"}	91	10107
2955	154.98	2	11	{"brand": "Levi s"}	91	10108
2956	154.98	6	11	{"brand": "Levi s"}	91	10109
2957	154.98	6	11	{"brand": "Levi s"}	91	10110
2958	154.98	2	11	{"brand": "Levi s"}	91	10111
2959	149.69	2	31	{"brand": "Levi s"}	91	10128
2960	149.69	2	31	{"brand": "Levi s"}	91	10129
2961	149.69	2	31	{"brand": "Levi s"}	91	10130
2962	149.69	2	31	{"brand": "Levi s"}	91	10131
2963	149.69	2	31	{"brand": "Levi s"}	91	10132
2964	149.69	2	31	{"brand": "Levi s"}	91	10133
2965	303.70	6	0	{"brand": "Uniqlo"}	92	10002
2966	303.70	18	0	{"brand": "Uniqlo"}	92	10003
2967	303.70	18	0	{"brand": "Uniqlo"}	92	10004
2968	303.70	6	0	{"brand": "Uniqlo"}	92	10005
2969	303.70	6	0	{"brand": "Uniqlo"}	92	10006
2970	303.70	18	0	{"brand": "Uniqlo"}	92	10007
2971	303.70	18	0	{"brand": "Uniqlo"}	92	10008
2972	303.70	6	0	{"brand": "Uniqlo"}	92	10009
2973	465.84	5	0	{"brand": "Uniqlo"}	92	10024
2974	465.84	5	0	{"brand": "Uniqlo"}	92	10025
2975	465.84	5	0	{"brand": "Uniqlo"}	92	10026
2976	465.84	5	0	{"brand": "Uniqlo"}	92	10027
2977	465.84	5	0	{"brand": "Uniqlo"}	92	10028
2978	465.84	5	0	{"brand": "Uniqlo"}	92	10029
2979	223.21	4	0	{"brand": "Uniqlo"}	92	10090
2980	223.21	4	0	{"brand": "Uniqlo"}	92	10091
2981	223.21	4	0	{"brand": "Uniqlo"}	92	10092
2982	223.21	4	0	{"brand": "Uniqlo"}	92	10093
2983	223.21	4	0	{"brand": "Uniqlo"}	92	10094
2984	223.21	4	0	{"brand": "Uniqlo"}	92	10095
2985	100.62	8	0	{"brand": "Uniqlo"}	92	10126
2986	100.62	8	0	{"brand": "Uniqlo"}	92	10127
2987	230.16	9	35	{"brand": "Uniqlo"}	92	10148
2988	230.16	3	35	{"brand": "Uniqlo"}	92	10149
2989	230.16	3	35	{"brand": "Uniqlo"}	92	10150
2990	230.16	9	35	{"brand": "Uniqlo"}	92	10151
2991	230.16	3	35	{"brand": "Uniqlo"}	92	10152
2992	230.16	3	35	{"brand": "Uniqlo"}	92	10153
2993	69.51	4	40	{"brand": "H&M"}	93	10010
2994	69.51	12	40	{"brand": "H&M"}	93	10011
2995	69.51	12	40	{"brand": "H&M"}	93	10012
2996	69.51	4	40	{"brand": "H&M"}	93	10013
2997	69.51	4	40	{"brand": "H&M"}	93	10014
2998	69.51	12	40	{"brand": "H&M"}	93	10015
2999	69.51	12	40	{"brand": "H&M"}	93	10016
3000	69.51	4	40	{"brand": "H&M"}	93	10017
3001	458.84	2	33	{"brand": "H&M"}	93	10046
3002	458.84	2	33	{"brand": "H&M"}	93	10047
3003	458.84	2	33	{"brand": "H&M"}	93	10048
3004	458.84	2	33	{"brand": "H&M"}	93	10049
3005	458.84	2	33	{"brand": "H&M"}	93	10050
3006	458.84	2	33	{"brand": "H&M"}	93	10051
3007	341.49	4	0	{"brand": "H&M"}	93	10118
3008	341.49	12	0	{"brand": "H&M"}	93	10119
3009	341.49	12	0	{"brand": "H&M"}	93	10120
3010	341.49	4	0	{"brand": "H&M"}	93	10121
3011	341.49	4	0	{"brand": "H&M"}	93	10122
3012	341.49	12	0	{"brand": "H&M"}	93	10123
3013	341.49	12	0	{"brand": "H&M"}	93	10124
3014	341.49	4	0	{"brand": "H&M"}	93	10125
3015	62.10	6	28	{"brand": "H&M"}	93	10142
3016	62.10	6	28	{"brand": "H&M"}	93	10143
3017	62.10	6	28	{"brand": "H&M"}	93	10144
3018	62.10	6	28	{"brand": "H&M"}	93	10145
3019	62.10	6	28	{"brand": "H&M"}	93	10146
3020	62.10	6	28	{"brand": "H&M"}	93	10147
3021	338.07	8	0	{"brand": "H&M"}	93	10206
3022	338.07	24	0	{"brand": "H&M"}	93	10207
3023	338.07	24	0	{"brand": "H&M"}	93	10208
3024	338.07	8	0	{"brand": "H&M"}	93	10209
3025	338.07	8	0	{"brand": "H&M"}	93	10210
3026	338.07	24	0	{"brand": "H&M"}	93	10211
3027	338.07	24	0	{"brand": "H&M"}	93	10212
3028	338.07	8	0	{"brand": "H&M"}	93	10213
3029	151.67	2	14	{"brand": "Levi s"}	94	10000
3030	151.67	2	14	{"brand": "Levi s"}	94	10001
3031	198.17	8	0	{"brand": "Levi s"}	94	10060
3032	198.17	24	0	{"brand": "Levi s"}	94	10061
3033	198.17	24	0	{"brand": "Levi s"}	94	10062
3034	198.17	8	0	{"brand": "Levi s"}	94	10063
3035	198.17	8	0	{"brand": "Levi s"}	94	10064
3036	198.17	24	0	{"brand": "Levi s"}	94	10065
3037	198.17	24	0	{"brand": "Levi s"}	94	10066
3038	198.17	8	0	{"brand": "Levi s"}	94	10067
3039	245.64	8	0	{"brand": "Levi s"}	94	10096
3040	245.64	24	0	{"brand": "Levi s"}	94	10097
3041	245.64	24	0	{"brand": "Levi s"}	94	10098
3042	245.64	8	0	{"brand": "Levi s"}	94	10099
3043	245.64	8	0	{"brand": "Levi s"}	94	10100
3044	245.64	24	0	{"brand": "Levi s"}	94	10101
3045	245.64	24	0	{"brand": "Levi s"}	94	10102
3046	245.64	8	0	{"brand": "Levi s"}	94	10103
3047	154.98	6	0	{"brand": "Levi s"}	94	10104
3048	154.98	18	0	{"brand": "Levi s"}	94	10105
3049	154.98	18	0	{"brand": "Levi s"}	94	10106
3050	154.98	6	0	{"brand": "Levi s"}	94	10107
3051	154.98	6	0	{"brand": "Levi s"}	94	10108
3052	154.98	18	0	{"brand": "Levi s"}	94	10109
3053	154.98	18	0	{"brand": "Levi s"}	94	10110
3054	154.98	6	0	{"brand": "Levi s"}	94	10111
3055	149.69	3	0	{"brand": "Levi s"}	94	10128
3056	149.69	3	0	{"brand": "Levi s"}	94	10129
3057	149.69	3	0	{"brand": "Levi s"}	94	10130
3058	149.69	3	0	{"brand": "Levi s"}	94	10131
3059	149.69	3	0	{"brand": "Levi s"}	94	10132
3060	149.69	3	0	{"brand": "Levi s"}	94	10133
3061	151.67	7	0	{"brand": "Levi s"}	95	10000
3062	151.67	7	0	{"brand": "Levi s"}	95	10001
3063	198.17	6	0	{"brand": "Levi s"}	95	10060
3064	198.17	18	0	{"brand": "Levi s"}	95	10061
3065	198.17	18	0	{"brand": "Levi s"}	95	10062
3066	198.17	6	0	{"brand": "Levi s"}	95	10063
3067	198.17	6	0	{"brand": "Levi s"}	95	10064
3068	198.17	18	0	{"brand": "Levi s"}	95	10065
3069	198.17	18	0	{"brand": "Levi s"}	95	10066
3070	198.17	6	0	{"brand": "Levi s"}	95	10067
3071	245.64	3	30	{"brand": "Levi s"}	95	10096
3072	245.64	9	30	{"brand": "Levi s"}	95	10097
3073	245.64	9	30	{"brand": "Levi s"}	95	10098
3074	245.64	3	30	{"brand": "Levi s"}	95	10099
3075	245.64	3	30	{"brand": "Levi s"}	95	10100
3076	245.64	9	30	{"brand": "Levi s"}	95	10101
3077	245.64	9	30	{"brand": "Levi s"}	95	10102
3078	245.64	3	30	{"brand": "Levi s"}	95	10103
3079	154.98	4	0	{"brand": "Levi s"}	95	10104
3080	154.98	12	0	{"brand": "Levi s"}	95	10105
3081	154.98	12	0	{"brand": "Levi s"}	95	10106
3082	154.98	4	0	{"brand": "Levi s"}	95	10107
3083	154.98	4	0	{"brand": "Levi s"}	95	10108
3084	154.98	12	0	{"brand": "Levi s"}	95	10109
3085	154.98	12	0	{"brand": "Levi s"}	95	10110
3086	154.98	4	0	{"brand": "Levi s"}	95	10111
3087	149.69	5	0	{"brand": "Levi s"}	95	10128
3088	149.69	5	0	{"brand": "Levi s"}	95	10129
3089	149.69	5	0	{"brand": "Levi s"}	95	10130
3090	149.69	5	0	{"brand": "Levi s"}	95	10131
3091	149.69	5	0	{"brand": "Levi s"}	95	10132
3092	149.69	5	0	{"brand": "Levi s"}	95	10133
3093	69.51	8	14	{"brand": "H&M"}	96	10010
3094	69.51	24	14	{"brand": "H&M"}	96	10011
3095	69.51	24	14	{"brand": "H&M"}	96	10012
3096	69.51	8	14	{"brand": "H&M"}	96	10013
3097	69.51	8	14	{"brand": "H&M"}	96	10014
3098	69.51	24	14	{"brand": "H&M"}	96	10015
3099	69.51	24	14	{"brand": "H&M"}	96	10016
3100	69.51	8	14	{"brand": "H&M"}	96	10017
3101	458.84	8	9	{"brand": "H&M"}	96	10046
3102	458.84	8	9	{"brand": "H&M"}	96	10047
3103	458.84	8	9	{"brand": "H&M"}	96	10048
3104	458.84	8	9	{"brand": "H&M"}	96	10049
3105	458.84	8	9	{"brand": "H&M"}	96	10050
3106	458.84	8	9	{"brand": "H&M"}	96	10051
3107	341.49	8	0	{"brand": "H&M"}	96	10118
3108	341.49	24	0	{"brand": "H&M"}	96	10119
3109	341.49	24	0	{"brand": "H&M"}	96	10120
3110	341.49	8	0	{"brand": "H&M"}	96	10121
3111	341.49	8	0	{"brand": "H&M"}	96	10122
3112	341.49	24	0	{"brand": "H&M"}	96	10123
3113	341.49	24	0	{"brand": "H&M"}	96	10124
3114	341.49	8	0	{"brand": "H&M"}	96	10125
3115	62.10	4	0	{"brand": "H&M"}	96	10142
3116	62.10	4	0	{"brand": "H&M"}	96	10143
3117	62.10	4	0	{"brand": "H&M"}	96	10144
3118	62.10	4	0	{"brand": "H&M"}	96	10145
3119	62.10	4	0	{"brand": "H&M"}	96	10146
3120	62.10	4	0	{"brand": "H&M"}	96	10147
3121	338.07	7	0	{"brand": "H&M"}	96	10206
3122	338.07	21	0	{"brand": "H&M"}	96	10207
3123	338.07	21	0	{"brand": "H&M"}	96	10208
3124	338.07	7	0	{"brand": "H&M"}	96	10209
3125	338.07	7	0	{"brand": "H&M"}	96	10210
3126	338.07	21	0	{"brand": "H&M"}	96	10211
3127	338.07	21	0	{"brand": "H&M"}	96	10212
3128	338.07	7	0	{"brand": "H&M"}	96	10213
3129	301.21	5	27	{"brand": "Zara"}	97	10250
3130	301.21	5	27	{"brand": "Zara"}	97	10251
3131	301.21	5	27	{"brand": "Zara"}	97	10252
3132	301.21	5	27	{"brand": "Zara"}	97	10253
3133	301.21	5	27	{"brand": "Zara"}	97	10254
3134	301.21	5	27	{"brand": "Zara"}	97	10255
3135	307.44	2	36	{"brand": "Zara"}	97	10360
3136	307.44	2	36	{"brand": "Zara"}	97	10361
3137	307.44	2	36	{"brand": "Zara"}	97	10362
3138	307.44	2	36	{"brand": "Zara"}	97	10363
3139	307.44	2	36	{"brand": "Zara"}	97	10364
3140	307.44	2	36	{"brand": "Zara"}	97	10365
3141	154.56	7	15	{"brand": "Zara"}	97	10396
3142	154.56	7	15	{"brand": "Zara"}	97	10397
3143	189.61	8	7	{"brand": "Zara"}	97	10480
3144	189.61	8	7	{"brand": "Zara"}	97	10481
3145	189.61	8	7	{"brand": "Zara"}	97	10482
3146	189.61	8	7	{"brand": "Zara"}	97	10483
3147	189.61	8	7	{"brand": "Zara"}	97	10484
3148	189.61	8	7	{"brand": "Zara"}	97	10485
3149	307.32	3	0	{"brand": "Zara"}	97	10502
3150	307.32	9	0	{"brand": "Zara"}	97	10503
3151	307.32	9	0	{"brand": "Zara"}	97	10504
3152	307.32	3	0	{"brand": "Zara"}	97	10505
3153	307.32	3	0	{"brand": "Zara"}	97	10506
3154	307.32	9	0	{"brand": "Zara"}	97	10507
3155	307.32	9	0	{"brand": "Zara"}	97	10508
3156	307.32	3	0	{"brand": "Zara"}	97	10509
3157	151.67	4	15	{"brand": "Levi s"}	98	10000
3158	151.67	4	15	{"brand": "Levi s"}	98	10001
3159	198.17	8	0	{"brand": "Levi s"}	98	10060
3160	198.17	24	0	{"brand": "Levi s"}	98	10061
3161	198.17	24	0	{"brand": "Levi s"}	98	10062
3162	198.17	8	0	{"brand": "Levi s"}	98	10063
3163	198.17	8	0	{"brand": "Levi s"}	98	10064
3164	198.17	24	0	{"brand": "Levi s"}	98	10065
3165	198.17	24	0	{"brand": "Levi s"}	98	10066
3166	198.17	8	0	{"brand": "Levi s"}	98	10067
3167	245.64	3	0	{"brand": "Levi s"}	98	10096
3168	245.64	9	0	{"brand": "Levi s"}	98	10097
3169	245.64	9	0	{"brand": "Levi s"}	98	10098
3170	245.64	3	0	{"brand": "Levi s"}	98	10099
3171	245.64	3	0	{"brand": "Levi s"}	98	10100
3172	245.64	9	0	{"brand": "Levi s"}	98	10101
3173	245.64	9	0	{"brand": "Levi s"}	98	10102
3174	245.64	3	0	{"brand": "Levi s"}	98	10103
3175	154.98	6	0	{"brand": "Levi s"}	98	10104
3176	154.98	18	0	{"brand": "Levi s"}	98	10105
3177	154.98	18	0	{"brand": "Levi s"}	98	10106
3178	154.98	6	0	{"brand": "Levi s"}	98	10107
3179	154.98	6	0	{"brand": "Levi s"}	98	10108
3180	154.98	18	0	{"brand": "Levi s"}	98	10109
3181	154.98	18	0	{"brand": "Levi s"}	98	10110
3182	154.98	6	0	{"brand": "Levi s"}	98	10111
3183	149.69	4	0	{"brand": "Levi s"}	98	10128
3184	149.69	4	0	{"brand": "Levi s"}	98	10129
3185	149.69	4	0	{"brand": "Levi s"}	98	10130
3186	149.69	4	0	{"brand": "Levi s"}	98	10131
3187	149.69	4	0	{"brand": "Levi s"}	98	10132
3188	149.69	4	0	{"brand": "Levi s"}	98	10133
3189	292.99	6	5	{"brand": "Adidas"}	99	10068
3190	292.99	6	5	{"brand": "Adidas"}	99	10069
3191	292.99	6	5	{"brand": "Adidas"}	99	10070
3192	292.99	6	5	{"brand": "Adidas"}	99	10071
3193	292.99	6	5	{"brand": "Adidas"}	99	10072
3194	292.99	6	5	{"brand": "Adidas"}	99	10073
3195	431.66	7	0	{"brand": "Adidas"}	99	10112
3196	431.66	7	0	{"brand": "Adidas"}	99	10113
3197	431.66	7	0	{"brand": "Adidas"}	99	10114
3198	431.66	7	0	{"brand": "Adidas"}	99	10115
3199	431.66	7	0	{"brand": "Adidas"}	99	10116
3200	431.66	7	0	{"brand": "Adidas"}	99	10117
3201	405.32	6	0	{"brand": "Adidas"}	99	10160
3202	405.32	18	0	{"brand": "Adidas"}	99	10161
3203	405.32	18	0	{"brand": "Adidas"}	99	10162
3204	405.32	6	0	{"brand": "Adidas"}	99	10163
3205	405.32	6	0	{"brand": "Adidas"}	99	10164
3206	405.32	18	0	{"brand": "Adidas"}	99	10165
3207	405.32	18	0	{"brand": "Adidas"}	99	10166
3208	405.32	6	0	{"brand": "Adidas"}	99	10167
3209	276.94	2	0	{"brand": "Adidas"}	99	10286
3210	276.94	6	0	{"brand": "Adidas"}	99	10287
3211	276.94	6	0	{"brand": "Adidas"}	99	10288
3212	276.94	2	0	{"brand": "Adidas"}	99	10289
3213	276.94	2	0	{"brand": "Adidas"}	99	10290
3214	276.94	6	0	{"brand": "Adidas"}	99	10291
3215	276.94	6	0	{"brand": "Adidas"}	99	10292
3216	276.94	2	0	{"brand": "Adidas"}	99	10293
3217	298.66	7	6	{"brand": "Adidas"}	99	10294
3218	298.66	21	6	{"brand": "Adidas"}	99	10295
3219	298.66	21	6	{"brand": "Adidas"}	99	10296
3220	298.66	7	6	{"brand": "Adidas"}	99	10297
3221	298.66	7	6	{"brand": "Adidas"}	99	10298
3222	298.66	21	6	{"brand": "Adidas"}	99	10299
3223	298.66	21	6	{"brand": "Adidas"}	99	10300
3224	298.66	7	6	{"brand": "Adidas"}	99	10301
3225	89.51	6	0	{"brand": "Nike"}	100	10082
3226	89.51	18	0	{"brand": "Nike"}	100	10083
3227	89.51	18	0	{"brand": "Nike"}	100	10084
3228	89.51	6	0	{"brand": "Nike"}	100	10085
3229	89.51	6	0	{"brand": "Nike"}	100	10086
3230	89.51	18	0	{"brand": "Nike"}	100	10087
3231	89.51	18	0	{"brand": "Nike"}	100	10088
3232	89.51	6	0	{"brand": "Nike"}	100	10089
3233	235.58	6	0	{"brand": "Nike"}	100	10154
3234	235.58	2	0	{"brand": "Nike"}	100	10155
3235	235.58	2	0	{"brand": "Nike"}	100	10156
3236	235.58	6	0	{"brand": "Nike"}	100	10157
3237	235.58	2	0	{"brand": "Nike"}	100	10158
3238	235.58	2	0	{"brand": "Nike"}	100	10159
3239	325.68	3	0	{"brand": "Nike"}	100	10168
3240	325.68	9	0	{"brand": "Nike"}	100	10169
3241	325.68	9	0	{"brand": "Nike"}	100	10170
3242	325.68	3	0	{"brand": "Nike"}	100	10171
3243	325.68	3	0	{"brand": "Nike"}	100	10172
3244	325.68	9	0	{"brand": "Nike"}	100	10173
3245	325.68	9	0	{"brand": "Nike"}	100	10174
3246	325.68	3	0	{"brand": "Nike"}	100	10175
3247	188.14	4	0	{"brand": "Nike"}	100	10228
3248	188.14	12	0	{"brand": "Nike"}	100	10229
3249	188.14	12	0	{"brand": "Nike"}	100	10230
3250	188.14	4	0	{"brand": "Nike"}	100	10231
3251	188.14	4	0	{"brand": "Nike"}	100	10232
3252	188.14	12	0	{"brand": "Nike"}	100	10233
3253	188.14	12	0	{"brand": "Nike"}	100	10234
3254	188.14	4	0	{"brand": "Nike"}	100	10235
3255	195.55	9	0	{"brand": "Nike"}	100	10330
3256	195.55	3	0	{"brand": "Nike"}	100	10331
3257	195.55	3	0	{"brand": "Nike"}	100	10332
3258	195.55	9	0	{"brand": "Nike"}	100	10333
3259	195.55	3	0	{"brand": "Nike"}	100	10334
3260	195.55	3	0	{"brand": "Nike"}	100	10335
\.


--
-- TOC entry 5053 (class 0 OID 16570)
-- Dependencies: 222
-- Data for Name: product_variants; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_variants (v_id, v_size, v_color, body_category, fit_type, quantity_on_hand, last_date, p_id, w_id) FROM stdin;
10000	OS	Burgundy	One Size	One Size	42	2026-01-29	1	9
10001	OS	Royal Blue	One Size	One Size	59	2026-02-26	1	9
10002	S	Beige	Unisex	Oversized	67	2026-02-15	2	13
10003	M	Beige	Unisex	Oversized	60	2026-01-02	2	13
10004	L	Beige	Unisex	Oversized	49	2026-03-15	2	13
10005	XL	Beige	Unisex	Oversized	17	2026-02-26	2	13
10006	S	White	Unisex	Oversized	41	2026-01-14	2	13
10007	M	White	Unisex	Oversized	45	2026-02-14	2	13
10008	L	White	Unisex	Oversized	56	2026-01-23	2	13
10009	XL	White	Unisex	Oversized	36	2026-01-14	2	13
10010	S	Beige	Unisex	Regular	63	2026-01-10	3	1
10011	M	Beige	Unisex	Regular	91	2026-02-22	3	1
10012	L	Beige	Unisex	Regular	25	2026-02-10	3	1
10013	XL	Beige	Unisex	Regular	14	2026-02-12	3	1
10014	S	Burgundy	Unisex	Regular	10	2026-01-08	3	1
10015	M	Burgundy	Unisex	Regular	37	2026-02-17	3	1
10016	L	Burgundy	Unisex	Regular	22	2026-02-10	3	1
10017	XL	Burgundy	Unisex	Regular	68	2026-01-15	3	1
10018	XXS	White	Kids	Regular	69	2026-01-23	4	9
10019	XS	White	Kids	Regular	33	2026-02-13	4	9
10020	S	White	Kids	Regular	89	2026-02-05	4	9
10021	XXS	Forest Green	Kids	Regular	46	2026-02-17	4	9
10022	XS	Forest Green	Kids	Regular	36	2026-01-11	4	9
10023	S	Forest Green	Kids	Regular	64	2026-03-07	4	9
10024	XXS	White	Kids	Slim	85	2026-03-16	5	7
10025	XS	White	Kids	Slim	74	2026-01-27	5	7
10026	S	White	Kids	Slim	80	2026-03-12	5	7
10027	XXS	Burgundy	Kids	Slim	70	2026-02-19	5	7
10028	XS	Burgundy	Kids	Slim	83	2026-01-07	5	7
10029	S	Burgundy	Kids	Slim	13	2026-03-11	5	7
10030	S	Burgundy	Adults	Regular	13	2026-01-30	6	12
10031	M	Burgundy	Adults	Regular	67	2026-02-24	6	12
10032	L	Burgundy	Adults	Regular	61	2026-03-26	6	12
10033	XL	Burgundy	Adults	Regular	25	2026-02-17	6	12
10034	S	White	Adults	Regular	43	2026-03-03	6	12
10035	M	White	Adults	Regular	17	2026-01-27	6	12
10036	L	White	Adults	Regular	38	2026-03-02	6	12
10037	XL	White	Adults	Regular	53	2026-03-23	6	12
10038	S	Royal Blue	Unisex	Regular	61	2026-03-16	7	3
10039	M	Royal Blue	Unisex	Regular	63	2026-01-17	7	3
10040	L	Royal Blue	Unisex	Regular	64	2026-01-07	7	3
10041	XL	Royal Blue	Unisex	Regular	24	2026-01-11	7	3
10042	S	Forest Green	Unisex	Regular	87	2026-03-07	7	3
10043	M	Forest Green	Unisex	Regular	23	2026-03-24	7	3
10044	L	Forest Green	Unisex	Regular	70	2026-01-24	7	3
10045	XL	Forest Green	Unisex	Regular	12	2026-01-08	7	3
10046	XXS	Forest Green	Kids	Regular	13	2026-02-28	8	2
10047	XS	Forest Green	Kids	Regular	86	2026-03-10	8	2
10048	S	Forest Green	Kids	Regular	93	2026-03-19	8	2
10049	XXS	Navy Blue	Kids	Regular	47	2026-03-27	8	2
10050	XS	Navy Blue	Kids	Regular	68	2026-02-11	8	2
10051	S	Navy Blue	Kids	Regular	33	2026-03-18	8	2
10052	S	Burgundy	Unisex	Oversized	61	2026-02-16	9	9
10053	M	Burgundy	Unisex	Oversized	52	2026-01-02	9	9
10054	L	Burgundy	Unisex	Oversized	49	2026-03-01	9	9
10055	XL	Burgundy	Unisex	Oversized	77	2026-01-02	9	9
10056	S	White	Unisex	Oversized	14	2026-01-09	9	9
10057	M	White	Unisex	Oversized	30	2026-02-18	9	9
10058	L	White	Unisex	Oversized	55	2026-03-14	9	9
10059	XL	White	Unisex	Oversized	85	2026-01-05	9	9
10060	S	Royal Blue	Maternity	Regular	92	2026-01-03	10	6
10061	M	Royal Blue	Maternity	Regular	87	2026-02-05	10	6
10062	L	Royal Blue	Maternity	Regular	58	2026-01-18	10	6
10063	XL	Royal Blue	Maternity	Regular	74	2026-01-30	10	6
10064	S	Beige	Maternity	Regular	76	2026-03-21	10	6
10065	M	Beige	Maternity	Regular	54	2026-02-07	10	6
10066	L	Beige	Maternity	Regular	41	2026-01-17	10	6
10067	XL	Beige	Maternity	Regular	69	2026-01-10	10	6
10068	XXS	Forest Green	Kids	Slim	60	2026-01-03	11	11
10069	XS	Forest Green	Kids	Slim	31	2026-03-08	11	11
10070	S	Forest Green	Kids	Slim	23	2026-03-04	11	11
10071	XXS	Beige	Kids	Slim	27	2026-03-04	11	11
10072	XS	Beige	Kids	Slim	10	2026-02-28	11	11
10073	S	Beige	Kids	Slim	28	2026-02-26	11	11
10074	S	White	Unisex	Slim	65	2026-02-14	12	3
10075	M	White	Unisex	Slim	60	2026-03-24	12	3
10076	L	White	Unisex	Slim	19	2026-03-15	12	3
10077	XL	White	Unisex	Slim	33	2026-02-25	12	3
10078	S	Royal Blue	Unisex	Slim	45	2026-01-16	12	3
10079	M	Royal Blue	Unisex	Slim	23	2026-03-26	12	3
10080	L	Royal Blue	Unisex	Slim	95	2026-02-14	12	3
10081	XL	Royal Blue	Unisex	Slim	91	2026-01-05	12	3
10082	S	Forest Green	Maternity	Regular	85	2026-03-15	13	3
10083	M	Forest Green	Maternity	Regular	95	2026-03-27	13	3
10084	L	Forest Green	Maternity	Regular	76	2026-03-08	13	3
10085	XL	Forest Green	Maternity	Regular	90	2026-01-09	13	3
10086	S	Charcoal Grey	Maternity	Regular	100	2026-02-23	13	3
10087	M	Charcoal Grey	Maternity	Regular	70	2026-02-14	13	3
10088	L	Charcoal Grey	Maternity	Regular	18	2026-03-08	13	3
10089	XL	Charcoal Grey	Maternity	Regular	23	2026-03-13	13	3
10090	XXS	Charcoal Grey	Kids	Oversized	21	2026-01-17	14	12
10091	XS	Charcoal Grey	Kids	Oversized	48	2026-02-02	14	12
10092	S	Charcoal Grey	Kids	Oversized	46	2026-03-06	14	12
10093	XXS	Forest Green	Kids	Oversized	74	2026-02-08	14	12
10094	XS	Forest Green	Kids	Oversized	15	2026-03-22	14	12
10095	S	Forest Green	Kids	Oversized	73	2026-01-07	14	12
10096	S	Beige	Adults	Slim	92	2026-01-06	15	10
10097	M	Beige	Adults	Slim	40	2026-02-26	15	10
10098	L	Beige	Adults	Slim	86	2026-01-16	15	10
10099	XL	Beige	Adults	Slim	92	2026-02-27	15	10
10100	S	Forest Green	Adults	Slim	64	2026-02-01	15	10
10101	M	Forest Green	Adults	Slim	46	2026-01-24	15	10
10102	L	Forest Green	Adults	Slim	36	2026-03-13	15	10
10103	XL	Forest Green	Adults	Slim	89	2026-02-09	15	10
10104	S	Beige	Unisex	Slim	66	2026-03-12	16	2
10105	M	Beige	Unisex	Slim	62	2026-01-18	16	2
10106	L	Beige	Unisex	Slim	32	2026-02-24	16	2
10107	XL	Beige	Unisex	Slim	22	2026-01-16	16	2
10108	S	Forest Green	Unisex	Slim	56	2026-01-29	16	2
10109	M	Forest Green	Unisex	Slim	23	2026-01-29	16	2
10110	L	Forest Green	Unisex	Slim	68	2026-03-27	16	2
10111	XL	Forest Green	Unisex	Slim	32	2026-03-08	16	2
10112	XXS	Royal Blue	Kids	Slim	66	2026-02-12	17	11
10113	XS	Royal Blue	Kids	Slim	37	2026-03-06	17	11
10114	S	Royal Blue	Kids	Slim	39	2026-02-12	17	11
10115	XXS	Navy Blue	Kids	Slim	49	2026-03-24	17	11
10116	XS	Navy Blue	Kids	Slim	20	2026-01-28	17	11
10117	S	Navy Blue	Kids	Slim	17	2026-03-28	17	11
10118	S	Forest Green	Unisex	Slim	32	2026-02-10	18	11
10119	M	Forest Green	Unisex	Slim	99	2026-01-02	18	11
10120	L	Forest Green	Unisex	Slim	73	2026-02-01	18	11
10121	XL	Forest Green	Unisex	Slim	85	2026-02-28	18	11
10122	S	White	Unisex	Slim	76	2026-01-12	18	11
10123	M	White	Unisex	Slim	90	2026-01-23	18	11
10124	L	White	Unisex	Slim	30	2026-01-22	18	11
10125	XL	White	Unisex	Slim	29	2026-01-09	18	11
10126	OS	Beige	One Size	One Size	89	2026-02-25	19	9
10127	OS	Royal Blue	One Size	One Size	43	2026-03-24	19	9
10128	XXS	Charcoal Grey	Kids	Oversized	36	2026-02-07	20	2
10129	XS	Charcoal Grey	Kids	Oversized	37	2026-01-29	20	2
10130	S	Charcoal Grey	Kids	Oversized	32	2026-01-15	20	2
10131	XXS	White	Kids	Oversized	87	2026-02-26	20	2
10132	XS	White	Kids	Oversized	21	2026-03-18	20	2
10133	S	White	Kids	Oversized	91	2026-01-24	20	2
10134	S	Black	Maternity	Regular	40	2026-02-01	21	4
10135	M	Black	Maternity	Regular	73	2026-02-25	21	4
10136	L	Black	Maternity	Regular	44	2026-01-13	21	4
10137	XL	Black	Maternity	Regular	35	2026-01-28	21	4
10138	S	Burgundy	Maternity	Regular	46	2026-03-02	21	4
10139	M	Burgundy	Maternity	Regular	78	2026-03-02	21	4
10140	L	Burgundy	Maternity	Regular	90	2026-03-05	21	4
10141	XL	Burgundy	Maternity	Regular	61	2026-02-21	21	4
10142	XXS	Navy Blue	Kids	Oversized	81	2026-03-10	22	9
10143	XS	Navy Blue	Kids	Oversized	88	2026-02-26	22	9
10144	S	Navy Blue	Kids	Oversized	94	2026-01-09	22	9
10145	XXS	Beige	Kids	Oversized	15	2026-01-16	22	9
10146	XS	Beige	Kids	Oversized	87	2026-03-16	22	9
10147	S	Beige	Kids	Oversized	16	2026-01-31	22	9
10148	L	Forest Green	Plus Size	Regular	80	2026-03-20	23	12
10149	XL	Forest Green	Plus Size	Regular	66	2026-02-07	23	12
10150	XXL	Forest Green	Plus Size	Regular	30	2026-02-18	23	12
10151	L	White	Plus Size	Regular	20	2026-01-16	23	12
10152	XL	White	Plus Size	Regular	75	2026-03-25	23	12
10153	XXL	White	Plus Size	Regular	20	2026-03-24	23	12
10154	L	Black	Plus Size	Regular	28	2026-01-15	24	6
10155	XL	Black	Plus Size	Regular	10	2026-02-04	24	6
10156	XXL	Black	Plus Size	Regular	79	2026-03-21	24	6
10157	L	White	Plus Size	Regular	88	2026-01-28	24	6
10158	XL	White	Plus Size	Regular	70	2026-02-16	24	6
10159	XXL	White	Plus Size	Regular	85	2026-03-08	24	6
10160	S	Burgundy	Adults	Regular	92	2026-01-14	25	13
10161	M	Burgundy	Adults	Regular	95	2026-03-26	25	13
10162	L	Burgundy	Adults	Regular	23	2026-02-02	25	13
10163	XL	Burgundy	Adults	Regular	76	2026-01-19	25	13
10164	S	Royal Blue	Adults	Regular	36	2026-02-14	25	13
10165	M	Royal Blue	Adults	Regular	37	2026-02-15	25	13
10166	L	Royal Blue	Adults	Regular	45	2026-01-12	25	13
10167	XL	Royal Blue	Adults	Regular	61	2026-01-06	25	13
10168	S	White	Maternity	Oversized	29	2026-03-08	26	9
10169	M	White	Maternity	Oversized	60	2026-02-19	26	9
10170	L	White	Maternity	Oversized	28	2026-02-14	26	9
10171	XL	White	Maternity	Oversized	97	2026-01-22	26	9
10172	S	Burgundy	Maternity	Oversized	95	2026-01-25	26	9
10173	M	Burgundy	Maternity	Oversized	18	2026-03-20	26	9
10174	L	Burgundy	Maternity	Oversized	55	2026-01-18	26	9
10175	XL	Burgundy	Maternity	Oversized	45	2026-02-05	26	9
10176	L	Royal Blue	Plus Size	Regular	33	2026-01-02	27	12
10177	XL	Royal Blue	Plus Size	Regular	42	2026-02-18	27	12
10178	XXL	Royal Blue	Plus Size	Regular	55	2026-03-19	27	12
10179	L	White	Plus Size	Regular	41	2026-01-07	27	12
10180	XL	White	Plus Size	Regular	65	2026-02-25	27	12
10181	XXL	White	Plus Size	Regular	81	2026-03-15	27	12
10182	OS	Charcoal Grey	One Size	One Size	97	2026-03-09	28	14
10183	OS	Black	One Size	One Size	62	2026-02-19	28	14
10184	S	Navy Blue	Maternity	Regular	50	2026-03-03	29	4
10185	M	Navy Blue	Maternity	Regular	33	2026-02-14	29	4
10186	L	Navy Blue	Maternity	Regular	21	2026-02-14	29	4
10187	XL	Navy Blue	Maternity	Regular	100	2026-01-17	29	4
10188	S	Black	Maternity	Regular	50	2026-02-19	29	4
10189	M	Black	Maternity	Regular	19	2026-02-04	29	4
10190	L	Black	Maternity	Regular	38	2026-03-24	29	4
10191	XL	Black	Maternity	Regular	88	2026-01-19	29	4
10192	S	Forest Green	Unisex	Regular	69	2026-02-06	30	13
10193	M	Forest Green	Unisex	Regular	92	2026-01-10	30	13
10194	L	Forest Green	Unisex	Regular	17	2026-02-07	30	13
10195	XL	Forest Green	Unisex	Regular	19	2026-02-06	30	13
10196	S	Navy Blue	Unisex	Regular	57	2026-02-27	30	13
10197	M	Navy Blue	Unisex	Regular	37	2026-01-06	30	13
10198	L	Navy Blue	Unisex	Regular	26	2026-01-05	30	13
10199	XL	Navy Blue	Unisex	Regular	48	2026-03-27	30	13
10200	XXS	Forest Green	Kids	Regular	19	2026-02-11	31	3
10201	XS	Forest Green	Kids	Regular	63	2026-01-19	31	3
10202	S	Forest Green	Kids	Regular	44	2026-01-25	31	3
10203	XXS	Burgundy	Kids	Regular	41	2026-01-26	31	3
10204	XS	Burgundy	Kids	Regular	19	2026-03-06	31	3
10205	S	Burgundy	Kids	Regular	54	2026-02-06	31	3
10206	S	Beige	Maternity	Slim	59	2026-02-13	32	11
10207	M	Beige	Maternity	Slim	34	2026-01-06	32	11
10208	L	Beige	Maternity	Slim	60	2026-01-02	32	11
10209	XL	Beige	Maternity	Slim	21	2026-02-25	32	11
10210	S	Forest Green	Maternity	Slim	98	2026-01-11	32	11
10211	M	Forest Green	Maternity	Slim	26	2026-01-05	32	11
10212	L	Forest Green	Maternity	Slim	67	2026-01-05	32	11
10213	XL	Forest Green	Maternity	Slim	36	2026-03-20	32	11
10214	XXS	Black	Kids	Oversized	70	2026-03-04	33	6
10215	XS	Black	Kids	Oversized	87	2026-02-04	33	6
10216	S	Black	Kids	Oversized	38	2026-01-22	33	6
10217	XXS	Forest Green	Kids	Oversized	58	2026-03-21	33	6
10218	XS	Forest Green	Kids	Oversized	76	2026-02-24	33	6
10219	S	Forest Green	Kids	Oversized	80	2026-01-02	33	6
10220	S	White	Adults	Slim	80	2026-02-24	34	4
10221	M	White	Adults	Slim	81	2026-03-18	34	4
10222	L	White	Adults	Slim	20	2026-01-26	34	4
10223	XL	White	Adults	Slim	22	2026-03-26	34	4
10224	S	Forest Green	Adults	Slim	39	2026-01-10	34	4
10225	M	Forest Green	Adults	Slim	17	2026-01-23	34	4
10226	L	Forest Green	Adults	Slim	50	2026-01-15	34	4
10227	XL	Forest Green	Adults	Slim	71	2026-02-07	34	4
10228	S	White	Unisex	Oversized	77	2026-03-15	35	12
10229	M	White	Unisex	Oversized	57	2026-02-18	35	12
10230	L	White	Unisex	Oversized	18	2026-01-07	35	12
10231	XL	White	Unisex	Oversized	85	2026-02-19	35	12
10232	S	Navy Blue	Unisex	Oversized	11	2026-03-14	35	12
10233	M	Navy Blue	Unisex	Oversized	89	2026-02-03	35	12
10234	L	Navy Blue	Unisex	Oversized	12	2026-03-24	35	12
10235	XL	Navy Blue	Unisex	Oversized	97	2026-03-20	35	12
10236	S	Royal Blue	Unisex	Regular	40	2026-02-15	36	11
10237	M	Royal Blue	Unisex	Regular	49	2026-03-17	36	11
10238	L	Royal Blue	Unisex	Regular	47	2026-01-30	36	11
10239	XL	Royal Blue	Unisex	Regular	23	2026-02-21	36	11
10240	S	White	Unisex	Regular	15	2026-01-16	36	11
10241	M	White	Unisex	Regular	50	2026-02-23	36	11
10242	L	White	Unisex	Regular	90	2026-02-13	36	11
10243	XL	White	Unisex	Regular	25	2026-03-02	36	11
10244	XXS	Beige	Kids	Oversized	16	2026-01-31	37	4
10245	XS	Beige	Kids	Oversized	43	2026-03-04	37	4
10246	S	Beige	Kids	Oversized	35	2026-02-17	37	4
10247	XXS	Black	Kids	Oversized	71	2026-03-21	37	4
10248	XS	Black	Kids	Oversized	14	2026-03-19	37	4
10249	S	Black	Kids	Oversized	15	2026-01-05	37	4
10250	XXS	Forest Green	Kids	Slim	77	2026-03-04	38	2
10251	XS	Forest Green	Kids	Slim	28	2026-02-15	38	2
10252	S	Forest Green	Kids	Slim	64	2026-01-21	38	2
10253	XXS	Burgundy	Kids	Slim	47	2026-02-07	38	2
10254	XS	Burgundy	Kids	Slim	58	2026-03-11	38	2
10255	S	Burgundy	Kids	Slim	29	2026-02-07	38	2
10256	S	Beige	Maternity	Oversized	81	2026-02-25	39	10
10257	M	Beige	Maternity	Oversized	42	2026-02-22	39	10
10258	L	Beige	Maternity	Oversized	59	2026-02-28	39	10
10259	XL	Beige	Maternity	Oversized	91	2026-03-02	39	10
10260	S	Black	Maternity	Oversized	58	2026-02-21	39	10
10261	M	Black	Maternity	Oversized	24	2026-03-13	39	10
10262	L	Black	Maternity	Oversized	89	2026-03-15	39	10
10263	XL	Black	Maternity	Oversized	85	2026-01-11	39	10
10264	S	Navy Blue	Unisex	Slim	54	2026-01-20	40	5
10265	M	Navy Blue	Unisex	Slim	20	2026-03-06	40	5
10266	L	Navy Blue	Unisex	Slim	69	2026-03-28	40	5
10267	XL	Navy Blue	Unisex	Slim	61	2026-01-30	40	5
10268	S	Black	Unisex	Slim	79	2026-02-09	40	5
10269	M	Black	Unisex	Slim	46	2026-03-06	40	5
10270	L	Black	Unisex	Slim	20	2026-02-20	40	5
10271	XL	Black	Unisex	Slim	73	2026-01-16	40	5
10272	S	Black	Unisex	Regular	29	2026-02-20	41	2
10273	M	Black	Unisex	Regular	98	2026-03-02	41	2
10274	L	Black	Unisex	Regular	60	2026-03-18	41	2
10275	XL	Black	Unisex	Regular	56	2026-02-04	41	2
10276	S	Charcoal Grey	Unisex	Regular	40	2026-02-07	41	2
10277	M	Charcoal Grey	Unisex	Regular	90	2026-03-15	41	2
10278	L	Charcoal Grey	Unisex	Regular	34	2026-02-02	41	2
10279	XL	Charcoal Grey	Unisex	Regular	20	2026-01-10	41	2
10280	XXS	Beige	Kids	Regular	66	2026-01-09	42	10
10281	XS	Beige	Kids	Regular	32	2026-01-22	42	10
10282	S	Beige	Kids	Regular	24	2026-03-26	42	10
10283	XXS	Royal Blue	Kids	Regular	97	2026-02-18	42	10
10284	XS	Royal Blue	Kids	Regular	29	2026-03-26	42	10
10285	S	Royal Blue	Kids	Regular	84	2026-03-05	42	10
10286	S	Black	Adults	Regular	22	2026-01-01	43	5
10287	M	Black	Adults	Regular	87	2026-02-26	43	5
10288	L	Black	Adults	Regular	27	2026-01-01	43	5
10289	XL	Black	Adults	Regular	99	2026-02-22	43	5
10290	S	Forest Green	Adults	Regular	55	2026-01-19	43	5
10291	M	Forest Green	Adults	Regular	86	2026-03-06	43	5
10292	L	Forest Green	Adults	Regular	83	2026-03-07	43	5
10293	XL	Forest Green	Adults	Regular	14	2026-01-23	43	5
10294	S	Charcoal Grey	Maternity	Regular	88	2026-01-28	44	12
10295	M	Charcoal Grey	Maternity	Regular	23	2026-03-10	44	12
10296	L	Charcoal Grey	Maternity	Regular	100	2026-02-18	44	12
10297	XL	Charcoal Grey	Maternity	Regular	63	2026-02-01	44	12
10298	S	Black	Maternity	Regular	44	2026-03-06	44	12
10299	M	Black	Maternity	Regular	32	2026-01-25	44	12
10300	L	Black	Maternity	Regular	96	2026-02-25	44	12
10301	XL	Black	Maternity	Regular	32	2026-03-04	44	12
10302	S	Burgundy	Maternity	Oversized	13	2026-02-16	45	1
10303	M	Burgundy	Maternity	Oversized	35	2026-01-14	45	1
10304	L	Burgundy	Maternity	Oversized	74	2026-01-16	45	1
10305	XL	Burgundy	Maternity	Oversized	75	2026-02-22	45	1
10306	S	Beige	Maternity	Oversized	18	2026-03-11	45	1
10307	M	Beige	Maternity	Oversized	44	2026-02-04	45	1
10308	L	Beige	Maternity	Oversized	11	2026-02-02	45	1
10309	XL	Beige	Maternity	Oversized	33	2026-03-17	45	1
10310	OS	Forest Green	One Size	One Size	27	2026-02-25	46	15
10311	OS	White	One Size	One Size	78	2026-02-07	46	15
10312	S	Beige	Unisex	Regular	22	2026-03-16	47	9
10313	M	Beige	Unisex	Regular	48	2026-03-08	47	9
10314	L	Beige	Unisex	Regular	31	2026-01-12	47	9
10315	XL	Beige	Unisex	Regular	65	2026-02-28	47	9
10316	S	Burgundy	Unisex	Regular	39	2026-02-18	47	9
10317	M	Burgundy	Unisex	Regular	22	2026-01-07	47	9
10318	L	Burgundy	Unisex	Regular	59	2026-03-03	47	9
10319	XL	Burgundy	Unisex	Regular	59	2026-02-02	47	9
10320	S	Beige	Maternity	Oversized	47	2026-02-13	48	6
10321	M	Beige	Maternity	Oversized	99	2026-02-12	48	6
10322	L	Beige	Maternity	Oversized	83	2026-03-11	48	6
10323	XL	Beige	Maternity	Oversized	19	2026-02-13	48	6
10324	S	Burgundy	Maternity	Oversized	22	2026-02-23	48	6
10325	M	Burgundy	Maternity	Oversized	26	2026-03-09	48	6
10326	L	Burgundy	Maternity	Oversized	42	2026-01-15	48	6
10327	XL	Burgundy	Maternity	Oversized	63	2026-03-13	48	6
10328	OS	Charcoal Grey	One Size	One Size	20	2026-02-28	49	15
10329	OS	Forest Green	One Size	One Size	11	2026-02-25	49	15
10330	L	Burgundy	Plus Size	Slim	79	2026-01-29	50	6
10331	XL	Burgundy	Plus Size	Slim	34	2026-03-19	50	6
10332	XXL	Burgundy	Plus Size	Slim	35	2026-02-12	50	6
10333	L	Forest Green	Plus Size	Slim	100	2026-03-11	50	6
10334	XL	Forest Green	Plus Size	Slim	59	2026-03-18	50	6
10335	XXL	Forest Green	Plus Size	Slim	27	2026-01-05	50	6
10336	S	Black	Maternity	Slim	17	2026-02-02	51	6
10337	M	Black	Maternity	Slim	33	2026-01-21	51	6
10338	L	Black	Maternity	Slim	100	2026-01-02	51	6
10339	XL	Black	Maternity	Slim	82	2026-03-14	51	6
10340	S	Beige	Maternity	Slim	19	2026-01-10	51	6
10341	M	Beige	Maternity	Slim	50	2026-02-21	51	6
10342	L	Beige	Maternity	Slim	46	2026-03-03	51	6
10343	XL	Beige	Maternity	Slim	10	2026-02-16	51	6
10344	L	Burgundy	Plus Size	Oversized	92	2026-01-10	52	5
10345	XL	Burgundy	Plus Size	Oversized	14	2026-02-28	52	5
10346	XXL	Burgundy	Plus Size	Oversized	92	2026-02-16	52	5
10347	L	Black	Plus Size	Oversized	97	2026-02-17	52	5
10348	XL	Black	Plus Size	Oversized	32	2026-01-29	52	5
10349	XXL	Black	Plus Size	Oversized	13	2026-02-24	52	5
10350	S	Black	Adults	Slim	94	2026-01-03	53	1
10351	M	Black	Adults	Slim	81	2026-02-06	53	1
10352	L	Black	Adults	Slim	34	2026-01-05	53	1
10353	XL	Black	Adults	Slim	23	2026-02-09	53	1
10354	S	Burgundy	Adults	Slim	52	2026-03-07	53	1
10355	M	Burgundy	Adults	Slim	57	2026-03-20	53	1
10356	L	Burgundy	Adults	Slim	95	2026-02-06	53	1
10357	XL	Burgundy	Adults	Slim	99	2026-03-13	53	1
10358	OS	White	One Size	One Size	97	2026-03-28	54	15
10359	OS	Burgundy	One Size	One Size	46	2026-02-03	54	15
10360	XXS	Navy Blue	Kids	Slim	84	2026-01-05	55	11
10361	XS	Navy Blue	Kids	Slim	23	2026-03-24	55	11
10362	S	Navy Blue	Kids	Slim	50	2026-01-16	55	11
10363	XXS	Charcoal Grey	Kids	Slim	17	2026-02-13	55	11
10364	XS	Charcoal Grey	Kids	Slim	26	2026-03-15	55	11
10365	S	Charcoal Grey	Kids	Slim	38	2026-03-06	55	11
10366	S	Charcoal Grey	Unisex	Regular	73	2026-03-21	56	7
10367	M	Charcoal Grey	Unisex	Regular	25	2026-02-28	56	7
10368	L	Charcoal Grey	Unisex	Regular	45	2026-02-19	56	7
10369	XL	Charcoal Grey	Unisex	Regular	83	2026-01-25	56	7
10370	S	Black	Unisex	Regular	94	2026-02-09	56	7
10371	M	Black	Unisex	Regular	45	2026-01-17	56	7
10372	L	Black	Unisex	Regular	95	2026-03-19	56	7
10373	XL	Black	Unisex	Regular	59	2026-02-14	56	7
10374	L	Forest Green	Plus Size	Regular	64	2026-03-18	57	3
10375	XL	Forest Green	Plus Size	Regular	14	2026-02-14	57	3
10376	XXL	Forest Green	Plus Size	Regular	61	2026-03-19	57	3
10377	L	White	Plus Size	Regular	98	2026-02-18	57	3
10378	XL	White	Plus Size	Regular	93	2026-02-05	57	3
10379	XXL	White	Plus Size	Regular	19	2026-03-19	57	3
10380	S	White	Adults	Regular	72	2026-02-17	58	6
10381	M	White	Adults	Regular	81	2026-01-30	58	6
10382	L	White	Adults	Regular	54	2026-03-11	58	6
10383	XL	White	Adults	Regular	28	2026-03-25	58	6
10384	S	Royal Blue	Adults	Regular	54	2026-01-02	58	6
10385	M	Royal Blue	Adults	Regular	55	2026-01-10	58	6
10386	L	Royal Blue	Adults	Regular	72	2026-01-08	58	6
10387	XL	Royal Blue	Adults	Regular	75	2026-01-22	58	6
10388	S	Burgundy	Unisex	Regular	34	2026-03-22	59	10
10389	M	Burgundy	Unisex	Regular	65	2026-02-12	59	10
10390	L	Burgundy	Unisex	Regular	41	2026-03-28	59	10
10391	XL	Burgundy	Unisex	Regular	55	2026-02-19	59	10
10392	S	White	Unisex	Regular	77	2026-02-13	59	10
10393	M	White	Unisex	Regular	39	2026-02-26	59	10
10394	L	White	Unisex	Regular	37	2026-03-10	59	10
10395	XL	White	Unisex	Regular	90	2026-02-18	59	10
10396	OS	White	One Size	One Size	64	2026-02-27	60	14
10397	OS	Burgundy	One Size	One Size	97	2026-03-16	60	14
10398	L	Navy Blue	Plus Size	Slim	34	2026-03-09	61	4
10399	XL	Navy Blue	Plus Size	Slim	24	2026-02-01	61	4
10400	XXL	Navy Blue	Plus Size	Slim	10	2026-03-03	61	4
10401	L	Charcoal Grey	Plus Size	Slim	48	2026-01-11	61	4
10402	XL	Charcoal Grey	Plus Size	Slim	46	2026-01-04	61	4
10403	XXL	Charcoal Grey	Plus Size	Slim	38	2026-01-26	61	4
10404	S	White	Adults	Regular	94	2026-03-19	62	10
10405	M	White	Adults	Regular	20	2026-03-08	62	10
10406	L	White	Adults	Regular	100	2026-03-14	62	10
10407	XL	White	Adults	Regular	52	2026-03-24	62	10
10408	S	Beige	Adults	Regular	68	2026-02-16	62	10
10409	M	Beige	Adults	Regular	98	2026-03-26	62	10
10410	L	Beige	Adults	Regular	27	2026-02-24	62	10
10411	XL	Beige	Adults	Regular	32	2026-02-25	62	10
10412	OS	Royal Blue	One Size	One Size	31	2026-01-18	63	14
10413	OS	White	One Size	One Size	20	2026-03-02	63	14
10414	OS	Burgundy	One Size	One Size	75	2026-03-06	64	14
10415	OS	Black	One Size	One Size	78	2026-01-08	64	14
10416	S	Burgundy	Unisex	Slim	70	2026-01-08	65	12
10417	M	Burgundy	Unisex	Slim	40	2026-03-19	65	12
10418	L	Burgundy	Unisex	Slim	31	2026-03-24	65	12
10419	XL	Burgundy	Unisex	Slim	24	2026-01-26	65	12
10420	S	Beige	Unisex	Slim	10	2026-03-18	65	12
10421	M	Beige	Unisex	Slim	94	2026-03-05	65	12
10422	L	Beige	Unisex	Slim	68	2026-03-03	65	12
10423	XL	Beige	Unisex	Slim	96	2026-02-26	65	12
10424	S	Charcoal Grey	Unisex	Oversized	36	2026-02-11	66	9
10425	M	Charcoal Grey	Unisex	Oversized	71	2026-03-23	66	9
10426	L	Charcoal Grey	Unisex	Oversized	78	2026-02-17	66	9
10427	XL	Charcoal Grey	Unisex	Oversized	40	2026-03-05	66	9
10428	S	Burgundy	Unisex	Oversized	36	2026-03-12	66	9
10429	M	Burgundy	Unisex	Oversized	87	2026-01-13	66	9
10430	L	Burgundy	Unisex	Oversized	26	2026-03-26	66	9
10431	XL	Burgundy	Unisex	Oversized	22	2026-03-14	66	9
10432	OS	White	One Size	One Size	77	2026-03-19	67	14
10433	OS	Navy Blue	One Size	One Size	60	2026-03-01	67	14
10434	S	Black	Adults	Oversized	54	2026-02-15	68	13
10435	M	Black	Adults	Oversized	67	2026-03-19	68	13
10436	L	Black	Adults	Oversized	47	2026-02-28	68	13
10437	XL	Black	Adults	Oversized	13	2026-03-02	68	13
10438	S	Beige	Adults	Oversized	98	2026-03-21	68	13
10439	M	Beige	Adults	Oversized	18	2026-01-27	68	13
10440	L	Beige	Adults	Oversized	32	2026-01-14	68	13
10441	XL	Beige	Adults	Oversized	73	2026-03-22	68	13
10442	L	White	Plus Size	Oversized	97	2026-01-03	69	13
10443	XL	White	Plus Size	Oversized	19	2026-01-15	69	13
10444	XXL	White	Plus Size	Oversized	21	2026-02-15	69	13
10445	L	Forest Green	Plus Size	Oversized	19	2026-02-17	69	13
10446	XL	Forest Green	Plus Size	Oversized	72	2026-02-08	69	13
10447	XXL	Forest Green	Plus Size	Oversized	68	2026-01-17	69	13
10448	L	White	Plus Size	Regular	66	2026-02-08	70	6
10449	XL	White	Plus Size	Regular	88	2026-03-16	70	6
10450	XXL	White	Plus Size	Regular	95	2026-01-21	70	6
10451	L	Navy Blue	Plus Size	Regular	86	2026-01-01	70	6
10452	XL	Navy Blue	Plus Size	Regular	64	2026-03-04	70	6
10453	XXL	Navy Blue	Plus Size	Regular	57	2026-03-27	70	6
10454	S	Forest Green	Maternity	Slim	26	2026-03-28	71	11
10455	M	Forest Green	Maternity	Slim	61	2026-02-21	71	11
10456	L	Forest Green	Maternity	Slim	64	2026-01-24	71	11
10457	XL	Forest Green	Maternity	Slim	51	2026-03-07	71	11
10458	S	Beige	Maternity	Slim	45	2026-02-13	71	11
10459	M	Beige	Maternity	Slim	44	2026-01-18	71	11
10460	L	Beige	Maternity	Slim	96	2026-03-20	71	11
10461	XL	Beige	Maternity	Slim	37	2026-01-21	71	11
10462	S	Black	Maternity	Slim	79	2026-01-21	72	11
10463	M	Black	Maternity	Slim	61	2026-02-16	72	11
10464	L	Black	Maternity	Slim	75	2026-02-24	72	11
10465	XL	Black	Maternity	Slim	38	2026-01-28	72	11
10466	S	White	Maternity	Slim	93	2026-01-28	72	11
10467	M	White	Maternity	Slim	96	2026-01-14	72	11
10468	L	White	Maternity	Slim	61	2026-03-25	72	11
10469	XL	White	Maternity	Slim	69	2026-02-23	72	11
10470	S	Forest Green	Adults	Slim	80	2026-03-10	73	11
10471	M	Forest Green	Adults	Slim	46	2026-01-12	73	11
10472	L	Forest Green	Adults	Slim	26	2026-03-15	73	11
10473	XL	Forest Green	Adults	Slim	58	2026-02-15	73	11
10474	S	Navy Blue	Adults	Slim	88	2026-02-13	73	11
10475	M	Navy Blue	Adults	Slim	64	2026-02-02	73	11
10476	L	Navy Blue	Adults	Slim	97	2026-01-06	73	11
10477	XL	Navy Blue	Adults	Slim	41	2026-02-14	73	11
10478	OS	Navy Blue	One Size	One Size	67	2026-03-19	74	15
10479	OS	White	One Size	One Size	29	2026-03-17	74	15
10480	XXS	Forest Green	Kids	Regular	61	2026-01-30	75	4
10481	XS	Forest Green	Kids	Regular	44	2026-01-18	75	4
10482	S	Forest Green	Kids	Regular	27	2026-03-20	75	4
10483	XXS	Navy Blue	Kids	Regular	91	2026-02-21	75	4
10484	XS	Navy Blue	Kids	Regular	30	2026-03-09	75	4
10485	S	Navy Blue	Kids	Regular	77	2026-01-21	75	4
10486	S	Royal Blue	Unisex	Slim	94	2026-02-13	76	10
10487	M	Royal Blue	Unisex	Slim	23	2026-02-25	76	10
10488	L	Royal Blue	Unisex	Slim	21	2026-03-08	76	10
10489	XL	Royal Blue	Unisex	Slim	50	2026-02-21	76	10
10490	S	Burgundy	Unisex	Slim	85	2026-03-18	76	10
10491	M	Burgundy	Unisex	Slim	65	2026-01-10	76	10
10492	L	Burgundy	Unisex	Slim	50	2026-02-14	76	10
10493	XL	Burgundy	Unisex	Slim	74	2026-03-15	76	10
10494	S	White	Unisex	Oversized	11	2026-01-18	77	4
10495	M	White	Unisex	Oversized	63	2026-03-28	77	4
10496	L	White	Unisex	Oversized	96	2026-01-01	77	4
10497	XL	White	Unisex	Oversized	12	2026-01-09	77	4
10498	S	Burgundy	Unisex	Oversized	75	2026-03-27	77	4
10499	M	Burgundy	Unisex	Oversized	68	2026-03-03	77	4
10500	L	Burgundy	Unisex	Oversized	71	2026-01-29	77	4
10501	XL	Burgundy	Unisex	Oversized	58	2026-01-11	77	4
10502	S	Burgundy	Maternity	Oversized	39	2026-01-02	78	10
10503	M	Burgundy	Maternity	Oversized	73	2026-03-10	78	10
10504	L	Burgundy	Maternity	Oversized	25	2026-02-11	78	10
10505	XL	Burgundy	Maternity	Oversized	83	2026-03-10	78	10
10506	S	Royal Blue	Maternity	Oversized	97	2026-02-23	78	10
10507	M	Royal Blue	Maternity	Oversized	46	2026-01-02	78	10
10508	L	Royal Blue	Maternity	Oversized	74	2026-02-03	78	10
10509	XL	Royal Blue	Maternity	Oversized	12	2026-02-01	78	10
10510	OS	Navy Blue	One Size	One Size	88	2026-01-08	79	14
10511	OS	Royal Blue	One Size	One Size	96	2026-03-17	79	14
10512	L	Forest Green	Plus Size	Regular	76	2026-01-01	80	7
10513	XL	Forest Green	Plus Size	Regular	47	2026-02-27	80	7
10514	XXL	Forest Green	Plus Size	Regular	47	2026-03-03	80	7
10515	L	Navy Blue	Plus Size	Regular	72	2026-01-10	80	7
10516	XL	Navy Blue	Plus Size	Regular	94	2026-02-23	80	7
10517	XXL	Navy Blue	Plus Size	Regular	47	2026-02-05	80	7
10518	S	Black	Unisex	Oversized	91	2026-01-07	81	13
10519	M	Black	Unisex	Oversized	55	2026-01-26	81	13
10520	L	Black	Unisex	Oversized	53	2026-01-20	81	13
10521	XL	Black	Unisex	Oversized	12	2026-01-28	81	13
10522	S	Charcoal Grey	Unisex	Oversized	91	2026-01-21	81	13
10523	M	Charcoal Grey	Unisex	Oversized	59	2026-02-25	81	13
10524	L	Charcoal Grey	Unisex	Oversized	12	2026-02-17	81	13
10525	XL	Charcoal Grey	Unisex	Oversized	61	2026-03-25	81	13
10526	S	Navy Blue	Unisex	Slim	52	2026-02-04	82	9
10527	M	Navy Blue	Unisex	Slim	77	2026-02-03	82	9
10528	L	Navy Blue	Unisex	Slim	82	2026-01-04	82	9
10529	XL	Navy Blue	Unisex	Slim	16	2026-02-07	82	9
10530	S	Forest Green	Unisex	Slim	32	2026-03-03	82	9
10531	M	Forest Green	Unisex	Slim	54	2026-02-18	82	9
10532	L	Forest Green	Unisex	Slim	11	2026-03-22	82	9
10533	XL	Forest Green	Unisex	Slim	69	2026-01-01	82	9
10534	XXS	Forest Green	Kids	Oversized	15	2026-03-07	83	12
10535	XS	Forest Green	Kids	Oversized	47	2026-02-20	83	12
10536	S	Forest Green	Kids	Oversized	67	2026-03-10	83	12
10537	XXS	Black	Kids	Oversized	41	2026-01-08	83	12
10538	XS	Black	Kids	Oversized	24	2026-02-21	83	12
10539	S	Black	Kids	Oversized	35	2026-03-12	83	12
10540	OS	Burgundy	One Size	One Size	14	2026-01-16	84	14
10541	OS	Forest Green	One Size	One Size	92	2026-01-29	84	14
10542	S	Charcoal Grey	Maternity	Oversized	21	2026-02-12	85	10
10543	M	Charcoal Grey	Maternity	Oversized	54	2026-01-03	85	10
10544	L	Charcoal Grey	Maternity	Oversized	88	2026-03-06	85	10
10545	XL	Charcoal Grey	Maternity	Oversized	24	2026-02-21	85	10
10546	S	Black	Maternity	Oversized	71	2026-03-15	85	10
10547	M	Black	Maternity	Oversized	88	2026-03-09	85	10
10548	L	Black	Maternity	Oversized	76	2026-01-24	85	10
10549	XL	Black	Maternity	Oversized	16	2026-02-07	85	10
10550	S	Navy Blue	Maternity	Regular	74	2026-03-13	86	13
10551	M	Navy Blue	Maternity	Regular	53	2026-01-19	86	13
10552	L	Navy Blue	Maternity	Regular	63	2026-03-07	86	13
10553	XL	Navy Blue	Maternity	Regular	15	2026-01-10	86	13
10554	S	Charcoal Grey	Maternity	Regular	34	2026-02-12	86	13
10555	M	Charcoal Grey	Maternity	Regular	89	2026-02-14	86	13
10556	L	Charcoal Grey	Maternity	Regular	86	2026-02-08	86	13
10557	XL	Charcoal Grey	Maternity	Regular	52	2026-03-08	86	13
10558	OS	White	One Size	One Size	40	2026-02-06	87	15
10559	OS	Beige	One Size	One Size	64	2026-02-05	87	15
10560	OS	Forest Green	One Size	One Size	51	2026-03-05	88	9
10561	OS	Navy Blue	One Size	One Size	19	2026-03-08	88	9
10562	40	Charcoal Grey	Men	Wide Fit	57	2026-03-23	89	8
10563	41	Charcoal Grey	Men	Wide Fit	89	2026-01-09	89	8
10564	42	Charcoal Grey	Men	Wide Fit	73	2026-03-22	89	8
10565	43	Charcoal Grey	Men	Wide Fit	75	2026-02-09	89	8
10566	44	Charcoal Grey	Men	Wide Fit	42	2026-03-03	89	8
10567	40	Black	Men	Wide Fit	62	2026-03-19	89	8
10568	41	Black	Men	Wide Fit	20	2026-01-11	89	8
10569	42	Black	Men	Wide Fit	50	2026-01-23	89	8
10570	43	Black	Men	Wide Fit	28	2026-02-24	89	8
10571	44	Black	Men	Wide Fit	91	2026-03-25	89	8
10572	L	Black	Plus Size	Slim	16	2026-03-27	90	6
10573	XL	Black	Plus Size	Slim	16	2026-01-05	90	6
10574	XXL	Black	Plus Size	Slim	31	2026-03-05	90	6
10575	L	White	Plus Size	Slim	93	2026-03-26	90	6
10576	XL	White	Plus Size	Slim	36	2026-02-07	90	6
10577	XXL	White	Plus Size	Slim	91	2026-03-04	90	6
10578	OS	Beige	One Size	One Size	55	2026-02-16	91	9
10579	OS	Charcoal Grey	One Size	One Size	57	2026-01-04	91	9
10580	XXS	Black	Kids	Oversized	49	2026-02-13	92	2
10581	XS	Black	Kids	Oversized	21	2026-03-03	92	2
10582	S	Black	Kids	Oversized	69	2026-02-03	92	2
10583	XXS	Burgundy	Kids	Oversized	80	2026-02-14	92	2
10584	XS	Burgundy	Kids	Oversized	60	2026-03-02	92	2
10585	S	Burgundy	Kids	Oversized	76	2026-01-07	92	2
10586	XXS	White	Kids	Slim	65	2026-02-24	93	13
10587	XS	White	Kids	Slim	51	2026-02-23	93	13
10588	S	White	Kids	Slim	38	2026-02-27	93	13
10589	XXS	Royal Blue	Kids	Slim	96	2026-01-26	93	13
10590	XS	Royal Blue	Kids	Slim	52	2026-01-25	93	13
10591	S	Royal Blue	Kids	Slim	32	2026-01-15	93	13
10592	OS	Forest Green	One Size	One Size	26	2026-02-15	94	15
10593	OS	Royal Blue	One Size	One Size	17	2026-03-14	94	15
10594	S	Burgundy	Unisex	Oversized	21	2026-01-18	95	6
10595	M	Burgundy	Unisex	Oversized	12	2026-02-26	95	6
10596	L	Burgundy	Unisex	Oversized	29	2026-02-02	95	6
10597	XL	Burgundy	Unisex	Oversized	79	2026-01-27	95	6
10598	S	Navy Blue	Unisex	Oversized	24	2026-03-06	95	6
10599	M	Navy Blue	Unisex	Oversized	44	2026-01-14	95	6
10600	L	Navy Blue	Unisex	Oversized	91	2026-02-03	95	6
10601	XL	Navy Blue	Unisex	Oversized	53	2026-03-28	95	6
10602	S	Beige	Maternity	Oversized	62	2026-02-13	96	12
10603	M	Beige	Maternity	Oversized	36	2026-02-02	96	12
10604	L	Beige	Maternity	Oversized	13	2026-02-26	96	12
10605	XL	Beige	Maternity	Oversized	81	2026-03-01	96	12
10606	S	White	Maternity	Oversized	63	2026-03-15	96	12
10607	M	White	Maternity	Oversized	95	2026-03-05	96	12
10608	L	White	Maternity	Oversized	28	2026-02-16	96	12
10609	XL	White	Maternity	Oversized	98	2026-02-02	96	12
10610	OS	Navy Blue	One Size	One Size	43	2026-01-05	97	15
10611	OS	Beige	One Size	One Size	49	2026-03-19	97	15
10612	XXS	Beige	Kids	Regular	71	2026-03-28	98	10
10613	XS	Beige	Kids	Regular	69	2026-01-20	98	10
10614	S	Beige	Kids	Regular	11	2026-01-26	98	10
10615	XXS	Burgundy	Kids	Regular	28	2026-02-15	98	10
10616	XS	Burgundy	Kids	Regular	89	2026-01-05	98	10
10617	S	Burgundy	Kids	Regular	98	2026-02-22	98	10
10618	36	White	Women	Standard Fit	37	2026-01-28	99	8
10619	37	White	Women	Standard Fit	65	2026-01-17	99	8
10620	38	White	Women	Standard Fit	34	2026-02-09	99	8
10621	39	White	Women	Standard Fit	56	2026-01-06	99	8
10622	40	White	Women	Standard Fit	77	2026-02-22	99	8
10623	36	Royal Blue	Women	Standard Fit	17	2026-03-16	99	8
10624	37	Royal Blue	Women	Standard Fit	16	2026-02-20	99	8
10625	38	Royal Blue	Women	Standard Fit	13	2026-02-17	99	8
10626	39	Royal Blue	Women	Standard Fit	12	2026-03-02	99	8
10627	40	Royal Blue	Women	Standard Fit	17	2026-01-01	99	8
10628	16	Forest Green	Infants	Standard Fit	58	2026-02-05	100	8
10629	17	Forest Green	Infants	Standard Fit	73	2026-01-18	100	8
10630	18	Forest Green	Infants	Standard Fit	53	2026-01-20	100	8
10631	19	Forest Green	Infants	Standard Fit	52	2026-01-28	100	8
10632	20	Forest Green	Infants	Standard Fit	44	2026-02-11	100	8
10633	16	Navy Blue	Infants	Standard Fit	82	2026-03-13	100	8
10634	17	Navy Blue	Infants	Standard Fit	46	2026-01-01	100	8
10635	18	Navy Blue	Infants	Standard Fit	31	2026-03-06	100	8
10636	19	Navy Blue	Infants	Standard Fit	18	2026-02-11	100	8
10637	20	Navy Blue	Infants	Standard Fit	51	2026-01-12	100	8
10638	OS	Navy Blue	One Size	One Size	82	2026-03-03	101	9
10639	OS	Black	One Size	One Size	81	2026-02-08	101	9
10640	L	White	Plus Size	Slim	37	2026-01-23	102	10
10641	XL	White	Plus Size	Slim	79	2026-02-28	102	10
10642	XXL	White	Plus Size	Slim	61	2026-01-17	102	10
10643	L	Burgundy	Plus Size	Slim	78	2026-03-13	102	10
10644	XL	Burgundy	Plus Size	Slim	63	2026-03-17	102	10
10645	XXL	Burgundy	Plus Size	Slim	39	2026-01-20	102	10
10646	S	White	Maternity	Slim	45	2026-02-01	103	4
10647	M	White	Maternity	Slim	27	2026-02-11	103	4
10648	L	White	Maternity	Slim	82	2026-02-21	103	4
10649	XL	White	Maternity	Slim	97	2026-03-04	103	4
10650	S	Forest Green	Maternity	Slim	33	2026-02-23	103	4
10651	M	Forest Green	Maternity	Slim	38	2026-02-04	103	4
10652	L	Forest Green	Maternity	Slim	29	2026-02-19	103	4
10653	XL	Forest Green	Maternity	Slim	19	2026-01-19	103	4
10654	S	Navy Blue	Maternity	Oversized	29	2026-03-02	104	4
10655	M	Navy Blue	Maternity	Oversized	49	2026-02-19	104	4
10656	L	Navy Blue	Maternity	Oversized	30	2026-03-19	104	4
10657	XL	Navy Blue	Maternity	Oversized	35	2026-01-14	104	4
10658	S	White	Maternity	Oversized	13	2026-03-13	104	4
10659	M	White	Maternity	Oversized	49	2026-02-13	104	4
10660	L	White	Maternity	Oversized	67	2026-02-03	104	4
10661	XL	White	Maternity	Oversized	58	2026-03-28	104	4
10662	S	Charcoal Grey	Maternity	Slim	94	2026-01-03	105	5
10663	M	Charcoal Grey	Maternity	Slim	17	2026-01-31	105	5
10664	L	Charcoal Grey	Maternity	Slim	22	2026-01-07	105	5
10665	XL	Charcoal Grey	Maternity	Slim	29	2026-01-05	105	5
10666	S	Navy Blue	Maternity	Slim	98	2026-03-04	105	5
10667	M	Navy Blue	Maternity	Slim	12	2026-03-23	105	5
10668	L	Navy Blue	Maternity	Slim	65	2026-01-31	105	5
10669	XL	Navy Blue	Maternity	Slim	68	2026-01-20	105	5
10670	L	Forest Green	Plus Size	Oversized	35	2026-02-26	106	12
10671	XL	Forest Green	Plus Size	Oversized	29	2026-01-07	106	12
10672	XXL	Forest Green	Plus Size	Oversized	60	2026-02-11	106	12
10673	L	Royal Blue	Plus Size	Oversized	20	2026-01-20	106	12
10674	XL	Royal Blue	Plus Size	Oversized	88	2026-01-22	106	12
10675	XXL	Royal Blue	Plus Size	Oversized	56	2026-02-28	106	12
10676	L	Beige	Plus Size	Regular	66	2026-01-20	107	13
10677	XL	Beige	Plus Size	Regular	67	2026-02-22	107	13
10678	XXL	Beige	Plus Size	Regular	44	2026-01-29	107	13
10679	L	White	Plus Size	Regular	92	2026-02-06	107	13
10680	XL	White	Plus Size	Regular	15	2026-03-14	107	13
10681	XXL	White	Plus Size	Regular	99	2026-03-05	107	13
10682	L	Forest Green	Plus Size	Regular	58	2026-02-19	108	13
10683	XL	Forest Green	Plus Size	Regular	67	2026-01-08	108	13
10684	XXL	Forest Green	Plus Size	Regular	57	2026-01-04	108	13
10685	L	Black	Plus Size	Regular	88	2026-03-15	108	13
10686	XL	Black	Plus Size	Regular	66	2026-03-11	108	13
10687	XXL	Black	Plus Size	Regular	84	2026-02-21	108	13
10688	S	Forest Green	Maternity	Regular	48	2026-01-06	109	2
10689	M	Forest Green	Maternity	Regular	20	2026-01-18	109	2
10690	L	Forest Green	Maternity	Regular	81	2026-03-23	109	2
10691	XL	Forest Green	Maternity	Regular	67	2026-01-27	109	2
10692	S	Royal Blue	Maternity	Regular	63	2026-02-02	109	2
10693	M	Royal Blue	Maternity	Regular	56	2026-02-20	109	2
10694	L	Royal Blue	Maternity	Regular	65	2026-01-02	109	2
10695	XL	Royal Blue	Maternity	Regular	30	2026-01-21	109	2
10696	OS	Navy Blue	One Size	One Size	56	2026-02-04	110	15
10697	OS	Burgundy	One Size	One Size	58	2026-01-26	110	15
10698	XXS	Navy Blue	Kids	Slim	85	2026-02-17	111	6
10699	XS	Navy Blue	Kids	Slim	79	2026-03-20	111	6
10700	S	Navy Blue	Kids	Slim	84	2026-01-25	111	6
10701	XXS	Beige	Kids	Slim	61	2026-02-12	111	6
10702	XS	Beige	Kids	Slim	72	2026-02-05	111	6
10703	S	Beige	Kids	Slim	14	2026-01-17	111	6
10704	S	White	Unisex	Regular	48	2026-03-03	112	6
10705	M	White	Unisex	Regular	92	2026-01-15	112	6
10706	L	White	Unisex	Regular	20	2026-02-11	112	6
10707	XL	White	Unisex	Regular	91	2026-01-14	112	6
10708	S	Burgundy	Unisex	Regular	46	2026-02-01	112	6
10709	M	Burgundy	Unisex	Regular	83	2026-03-19	112	6
10710	L	Burgundy	Unisex	Regular	70	2026-02-21	112	6
10711	XL	Burgundy	Unisex	Regular	60	2026-03-10	112	6
10712	S	Royal Blue	Unisex	Oversized	34	2026-03-13	113	12
10713	M	Royal Blue	Unisex	Oversized	82	2026-03-04	113	12
10714	L	Royal Blue	Unisex	Oversized	88	2026-02-10	113	12
10715	XL	Royal Blue	Unisex	Oversized	63	2026-02-27	113	12
10716	S	Charcoal Grey	Unisex	Oversized	21	2026-02-10	113	12
10717	M	Charcoal Grey	Unisex	Oversized	82	2026-02-21	113	12
10718	L	Charcoal Grey	Unisex	Oversized	79	2026-01-15	113	12
10719	XL	Charcoal Grey	Unisex	Oversized	51	2026-01-05	113	12
10720	OS	Beige	One Size	One Size	83	2026-02-06	114	9
10721	OS	Royal Blue	One Size	One Size	31	2026-01-10	114	9
10722	OS	White	One Size	One Size	86	2026-03-14	115	15
10723	OS	Black	One Size	One Size	45	2026-01-04	115	15
10724	OS	Black	One Size	One Size	25	2026-01-17	116	9
10725	OS	Navy Blue	One Size	One Size	36	2026-02-17	116	9
10726	L	Black	Plus Size	Oversized	35	2026-02-28	117	1
10727	XL	Black	Plus Size	Oversized	37	2026-01-01	117	1
10728	XXL	Black	Plus Size	Oversized	59	2026-02-20	117	1
10729	L	Burgundy	Plus Size	Oversized	56	2026-03-06	117	1
10730	XL	Burgundy	Plus Size	Oversized	84	2026-01-20	117	1
10731	XXL	Burgundy	Plus Size	Oversized	45	2026-02-01	117	1
10732	S	Royal Blue	Adults	Slim	51	2026-03-24	118	10
10733	M	Royal Blue	Adults	Slim	19	2026-02-28	118	10
10734	L	Royal Blue	Adults	Slim	79	2026-01-22	118	10
10735	XL	Royal Blue	Adults	Slim	98	2026-03-16	118	10
10736	S	White	Adults	Slim	60	2026-02-14	118	10
10737	M	White	Adults	Slim	21	2026-03-18	118	10
10738	L	White	Adults	Slim	62	2026-03-01	118	10
10739	XL	White	Adults	Slim	53	2026-02-07	118	10
10740	OS	Beige	One Size	One Size	66	2026-02-11	119	14
10741	OS	White	One Size	One Size	26	2026-01-27	119	14
10742	OS	Royal Blue	One Size	One Size	31	2026-01-24	120	15
10743	OS	Black	One Size	One Size	84	2026-02-13	120	15
10744	L	Burgundy	Plus Size	Slim	51	2026-02-11	121	10
10745	XL	Burgundy	Plus Size	Slim	34	2026-01-01	121	10
10746	XXL	Burgundy	Plus Size	Slim	57	2026-01-14	121	10
10747	L	Forest Green	Plus Size	Slim	80	2026-02-14	121	10
10748	XL	Forest Green	Plus Size	Slim	99	2026-01-11	121	10
10749	XXL	Forest Green	Plus Size	Slim	72	2026-02-10	121	10
10750	L	Navy Blue	Plus Size	Slim	85	2026-02-05	122	12
10751	XL	Navy Blue	Plus Size	Slim	68	2026-01-01	122	12
10752	XXL	Navy Blue	Plus Size	Slim	85	2026-03-17	122	12
10753	L	White	Plus Size	Slim	33	2026-03-02	122	12
10754	XL	White	Plus Size	Slim	84	2026-02-19	122	12
10755	XXL	White	Plus Size	Slim	40	2026-02-27	122	12
10756	S	Beige	Maternity	Oversized	66	2026-03-15	123	7
10757	M	Beige	Maternity	Oversized	50	2026-03-25	123	7
10758	L	Beige	Maternity	Oversized	68	2026-01-31	123	7
10759	XL	Beige	Maternity	Oversized	78	2026-03-22	123	7
10760	S	Forest Green	Maternity	Oversized	57	2026-02-05	123	7
10761	M	Forest Green	Maternity	Oversized	68	2026-01-12	123	7
10762	L	Forest Green	Maternity	Oversized	62	2026-02-05	123	7
10763	XL	Forest Green	Maternity	Oversized	39	2026-02-21	123	7
10764	S	Charcoal Grey	Adults	Oversized	21	2026-03-19	124	11
10765	M	Charcoal Grey	Adults	Oversized	51	2026-03-03	124	11
10766	L	Charcoal Grey	Adults	Oversized	89	2026-02-22	124	11
10767	XL	Charcoal Grey	Adults	Oversized	10	2026-01-14	124	11
10768	S	Royal Blue	Adults	Oversized	25	2026-01-16	124	11
10769	M	Royal Blue	Adults	Oversized	43	2026-03-23	124	11
10770	L	Royal Blue	Adults	Oversized	29	2026-03-06	124	11
10771	XL	Royal Blue	Adults	Oversized	37	2026-02-13	124	11
10772	S	Royal Blue	Maternity	Slim	20	2026-01-13	125	7
10773	M	Royal Blue	Maternity	Slim	43	2026-01-23	125	7
10774	L	Royal Blue	Maternity	Slim	19	2026-02-07	125	7
10775	XL	Royal Blue	Maternity	Slim	55	2026-02-06	125	7
10776	S	Forest Green	Maternity	Slim	56	2026-03-18	125	7
10777	M	Forest Green	Maternity	Slim	85	2026-01-27	125	7
10778	L	Forest Green	Maternity	Slim	69	2026-01-16	125	7
10779	XL	Forest Green	Maternity	Slim	78	2026-02-02	125	7
10780	L	Burgundy	Plus Size	Regular	97	2026-01-07	126	1
10781	XL	Burgundy	Plus Size	Regular	32	2026-02-19	126	1
10782	XXL	Burgundy	Plus Size	Regular	31	2026-02-21	126	1
10783	L	Navy Blue	Plus Size	Regular	89	2026-02-07	126	1
10784	XL	Navy Blue	Plus Size	Regular	14	2026-03-28	126	1
10785	XXL	Navy Blue	Plus Size	Regular	61	2026-02-06	126	1
10786	L	Forest Green	Plus Size	Slim	34	2026-02-02	127	12
10787	XL	Forest Green	Plus Size	Slim	13	2026-01-26	127	12
10788	XXL	Forest Green	Plus Size	Slim	99	2026-03-10	127	12
10789	L	Burgundy	Plus Size	Slim	88	2026-02-02	127	12
10790	XL	Burgundy	Plus Size	Slim	56	2026-01-15	127	12
10791	XXL	Burgundy	Plus Size	Slim	17	2026-02-04	127	12
10792	S	White	Adults	Regular	52	2026-02-01	128	4
10793	M	White	Adults	Regular	10	2026-01-17	128	4
10794	L	White	Adults	Regular	92	2026-01-12	128	4
10795	XL	White	Adults	Regular	61	2026-03-23	128	4
10796	S	Forest Green	Adults	Regular	33	2026-03-08	128	4
10797	M	Forest Green	Adults	Regular	100	2026-01-11	128	4
10798	L	Forest Green	Adults	Regular	43	2026-02-01	128	4
10799	XL	Forest Green	Adults	Regular	26	2026-01-01	128	4
10800	S	Black	Unisex	Slim	90	2026-02-27	129	5
10801	M	Black	Unisex	Slim	41	2026-03-28	129	5
10802	L	Black	Unisex	Slim	86	2026-01-17	129	5
10803	XL	Black	Unisex	Slim	40	2026-01-12	129	5
10804	S	Beige	Unisex	Slim	23	2026-03-23	129	5
10805	M	Beige	Unisex	Slim	94	2026-03-22	129	5
10806	L	Beige	Unisex	Slim	100	2026-03-07	129	5
10807	XL	Beige	Unisex	Slim	24	2026-03-20	129	5
10808	XXS	Navy Blue	Kids	Regular	84	2026-03-24	130	12
10809	XS	Navy Blue	Kids	Regular	25	2026-01-11	130	12
10810	S	Navy Blue	Kids	Regular	100	2026-02-01	130	12
10811	XXS	White	Kids	Regular	78	2026-03-04	130	12
10812	XS	White	Kids	Regular	48	2026-03-27	130	12
10813	S	White	Kids	Regular	91	2026-02-25	130	12
10814	L	Forest Green	Plus Size	Oversized	28	2026-03-17	131	13
10815	XL	Forest Green	Plus Size	Oversized	90	2026-03-20	131	13
10816	XXL	Forest Green	Plus Size	Oversized	31	2026-02-16	131	13
10817	L	Charcoal Grey	Plus Size	Oversized	80	2026-01-05	131	13
10818	XL	Charcoal Grey	Plus Size	Oversized	78	2026-03-01	131	13
10819	XXL	Charcoal Grey	Plus Size	Oversized	51	2026-03-04	131	13
10820	S	Beige	Adults	Oversized	79	2026-02-03	132	10
10821	M	Beige	Adults	Oversized	44	2026-02-20	132	10
10822	L	Beige	Adults	Oversized	80	2026-01-13	132	10
10823	XL	Beige	Adults	Oversized	45	2026-02-26	132	10
10824	S	Navy Blue	Adults	Oversized	96	2026-03-25	132	10
10825	M	Navy Blue	Adults	Oversized	11	2026-03-11	132	10
10826	L	Navy Blue	Adults	Oversized	99	2026-02-22	132	10
10827	XL	Navy Blue	Adults	Oversized	38	2026-01-20	132	10
10828	L	Black	Plus Size	Regular	28	2026-02-25	133	4
10829	XL	Black	Plus Size	Regular	91	2026-01-31	133	4
10830	XXL	Black	Plus Size	Regular	79	2026-01-10	133	4
10831	L	Royal Blue	Plus Size	Regular	57	2026-03-22	133	4
10832	XL	Royal Blue	Plus Size	Regular	38	2026-01-09	133	4
10833	XXL	Royal Blue	Plus Size	Regular	13	2026-03-02	133	4
10834	XXS	Forest Green	Kids	Oversized	44	2026-02-08	134	11
10835	XS	Forest Green	Kids	Oversized	19	2026-01-22	134	11
10836	S	Forest Green	Kids	Oversized	88	2026-01-23	134	11
10837	XXS	Burgundy	Kids	Oversized	76	2026-03-25	134	11
10838	XS	Burgundy	Kids	Oversized	50	2026-01-24	134	11
10839	S	Burgundy	Kids	Oversized	35	2026-02-20	134	11
10840	S	Black	Adults	Slim	12	2026-02-19	135	10
10841	M	Black	Adults	Slim	44	2026-03-26	135	10
10842	L	Black	Adults	Slim	24	2026-02-09	135	10
10843	XL	Black	Adults	Slim	57	2026-01-06	135	10
10844	S	Charcoal Grey	Adults	Slim	60	2026-01-03	135	10
10845	M	Charcoal Grey	Adults	Slim	90	2026-03-12	135	10
10846	L	Charcoal Grey	Adults	Slim	33	2026-02-06	135	10
10847	XL	Charcoal Grey	Adults	Slim	53	2026-01-04	135	10
10848	OS	Charcoal Grey	One Size	One Size	92	2026-01-31	136	9
10849	OS	White	One Size	One Size	23	2026-02-25	136	9
10850	S	Burgundy	Unisex	Regular	24	2026-03-08	137	12
10851	M	Burgundy	Unisex	Regular	56	2026-03-12	137	12
10852	L	Burgundy	Unisex	Regular	94	2026-01-29	137	12
10853	XL	Burgundy	Unisex	Regular	55	2026-01-01	137	12
10854	S	Beige	Unisex	Regular	40	2026-01-29	137	12
10855	M	Beige	Unisex	Regular	47	2026-03-10	137	12
10856	L	Beige	Unisex	Regular	80	2026-02-02	137	12
10857	XL	Beige	Unisex	Regular	100	2026-03-22	137	12
10858	S	Forest Green	Maternity	Oversized	48	2026-01-27	138	2
10859	M	Forest Green	Maternity	Oversized	80	2026-01-27	138	2
10860	L	Forest Green	Maternity	Oversized	30	2026-02-28	138	2
10861	XL	Forest Green	Maternity	Oversized	79	2026-02-19	138	2
10862	S	Burgundy	Maternity	Oversized	62	2026-01-26	138	2
10863	M	Burgundy	Maternity	Oversized	28	2026-01-21	138	2
10864	L	Burgundy	Maternity	Oversized	55	2026-03-16	138	2
10865	XL	Burgundy	Maternity	Oversized	26	2026-02-05	138	2
10866	XXS	Black	Kids	Slim	48	2026-03-15	139	2
10867	XS	Black	Kids	Slim	33	2026-01-31	139	2
10868	S	Black	Kids	Slim	83	2026-03-13	139	2
10869	XXS	Beige	Kids	Slim	40	2026-02-05	139	2
10870	XS	Beige	Kids	Slim	87	2026-03-16	139	2
10871	S	Beige	Kids	Slim	21	2026-03-08	139	2
10872	L	Black	Plus Size	Slim	78	2026-03-13	140	4
10873	XL	Black	Plus Size	Slim	55	2026-01-21	140	4
10874	XXL	Black	Plus Size	Slim	41	2026-02-16	140	4
10875	L	Forest Green	Plus Size	Slim	77	2026-01-16	140	4
10876	XL	Forest Green	Plus Size	Slim	17	2026-03-12	140	4
10877	XXL	Forest Green	Plus Size	Slim	23	2026-03-13	140	4
10878	S	Beige	Adults	Oversized	72	2026-02-12	141	2
10879	M	Beige	Adults	Oversized	35	2026-01-29	141	2
10880	L	Beige	Adults	Oversized	24	2026-01-22	141	2
10881	XL	Beige	Adults	Oversized	49	2026-01-02	141	2
10882	S	Burgundy	Adults	Oversized	49	2026-03-06	141	2
10883	M	Burgundy	Adults	Oversized	18	2026-03-09	141	2
10884	L	Burgundy	Adults	Oversized	69	2026-02-23	141	2
10885	XL	Burgundy	Adults	Oversized	48	2026-01-31	141	2
10886	S	Royal Blue	Maternity	Regular	79	2026-03-10	142	10
10887	M	Royal Blue	Maternity	Regular	97	2026-01-14	142	10
10888	L	Royal Blue	Maternity	Regular	52	2026-03-24	142	10
10889	XL	Royal Blue	Maternity	Regular	87	2026-01-05	142	10
10890	S	Burgundy	Maternity	Regular	60	2026-03-19	142	10
10891	M	Burgundy	Maternity	Regular	75	2026-01-06	142	10
10892	L	Burgundy	Maternity	Regular	14	2026-01-16	142	10
10893	XL	Burgundy	Maternity	Regular	11	2026-01-06	142	10
10894	L	White	Plus Size	Slim	97	2026-03-08	143	4
10895	XL	White	Plus Size	Slim	32	2026-01-12	143	4
10896	XXL	White	Plus Size	Slim	40	2026-01-09	143	4
10897	L	Navy Blue	Plus Size	Slim	72	2026-03-21	143	4
10898	XL	Navy Blue	Plus Size	Slim	11	2026-03-09	143	4
10899	XXL	Navy Blue	Plus Size	Slim	94	2026-01-01	143	4
10900	OS	Navy Blue	One Size	One Size	93	2026-02-06	144	9
10901	OS	Royal Blue	One Size	One Size	23	2026-03-20	144	9
10902	XXS	Navy Blue	Kids	Oversized	21	2026-03-22	145	10
10903	XS	Navy Blue	Kids	Oversized	33	2026-02-12	145	10
10904	S	Navy Blue	Kids	Oversized	37	2026-02-12	145	10
10905	XXS	Burgundy	Kids	Oversized	36	2026-01-09	145	10
10906	XS	Burgundy	Kids	Oversized	33	2026-01-28	145	10
10907	S	Burgundy	Kids	Oversized	41	2026-01-15	145	10
10908	OS	Burgundy	One Size	One Size	59	2026-02-20	146	9
10909	OS	White	One Size	One Size	74	2026-02-10	146	9
10910	S	Navy Blue	Adults	Slim	42	2026-01-12	147	10
10911	M	Navy Blue	Adults	Slim	24	2026-03-22	147	10
10912	L	Navy Blue	Adults	Slim	97	2026-01-28	147	10
10913	XL	Navy Blue	Adults	Slim	72	2026-03-04	147	10
10914	S	Forest Green	Adults	Slim	53	2026-02-08	147	10
10915	M	Forest Green	Adults	Slim	79	2026-01-17	147	10
10916	L	Forest Green	Adults	Slim	92	2026-01-01	147	10
10917	XL	Forest Green	Adults	Slim	10	2026-01-31	147	10
10918	OS	Charcoal Grey	One Size	One Size	77	2026-02-05	148	15
10919	OS	Black	One Size	One Size	35	2026-01-07	148	15
10920	S	Charcoal Grey	Maternity	Slim	99	2026-03-18	149	4
10921	M	Charcoal Grey	Maternity	Slim	41	2026-01-14	149	4
10922	L	Charcoal Grey	Maternity	Slim	81	2026-01-04	149	4
10923	XL	Charcoal Grey	Maternity	Slim	18	2026-02-18	149	4
10924	S	Black	Maternity	Slim	46	2026-03-18	149	4
10925	M	Black	Maternity	Slim	72	2026-03-13	149	4
10926	L	Black	Maternity	Slim	36	2026-01-01	149	4
10927	XL	Black	Maternity	Slim	97	2026-01-08	149	4
10928	XXS	Black	Kids	Regular	90	2026-01-07	150	6
10929	XS	Black	Kids	Regular	83	2026-02-06	150	6
10930	S	Black	Kids	Regular	52	2026-01-03	150	6
10931	XXS	Beige	Kids	Regular	35	2026-01-25	150	6
10932	XS	Beige	Kids	Regular	67	2026-01-08	150	6
10933	S	Beige	Kids	Regular	82	2026-03-01	150	6
10934	S	Burgundy	Adults	Regular	42	2026-02-22	151	13
10935	M	Burgundy	Adults	Regular	13	2026-01-26	151	13
10936	L	Burgundy	Adults	Regular	92	2026-02-16	151	13
10937	XL	Burgundy	Adults	Regular	97	2026-02-19	151	13
10938	S	Charcoal Grey	Adults	Regular	95	2026-03-15	151	13
10939	M	Charcoal Grey	Adults	Regular	47	2026-02-03	151	13
10940	L	Charcoal Grey	Adults	Regular	81	2026-02-15	151	13
10941	XL	Charcoal Grey	Adults	Regular	53	2026-03-20	151	13
10942	OS	Charcoal Grey	One Size	One Size	95	2026-02-14	152	15
10943	OS	White	One Size	One Size	39	2026-02-16	152	15
10944	L	Beige	Plus Size	Slim	89	2026-01-19	153	10
10945	XL	Beige	Plus Size	Slim	91	2026-01-26	153	10
10946	XXL	Beige	Plus Size	Slim	79	2026-03-06	153	10
10947	L	White	Plus Size	Slim	27	2026-01-12	153	10
10948	XL	White	Plus Size	Slim	86	2026-01-02	153	10
10949	XXL	White	Plus Size	Slim	23	2026-02-11	153	10
10950	XXS	Charcoal Grey	Kids	Regular	33	2026-03-03	154	7
10951	XS	Charcoal Grey	Kids	Regular	51	2026-01-19	154	7
10952	S	Charcoal Grey	Kids	Regular	68	2026-03-06	154	7
10953	XXS	White	Kids	Regular	63	2026-03-02	154	7
10954	XS	White	Kids	Regular	25	2026-03-27	154	7
10955	S	White	Kids	Regular	18	2026-03-22	154	7
10956	S	Beige	Adults	Regular	100	2026-01-24	155	2
10957	M	Beige	Adults	Regular	57	2026-02-10	155	2
10958	L	Beige	Adults	Regular	11	2026-01-17	155	2
10959	XL	Beige	Adults	Regular	96	2026-03-02	155	2
10960	S	Black	Adults	Regular	32	2026-03-20	155	2
10961	M	Black	Adults	Regular	53	2026-01-08	155	2
10962	L	Black	Adults	Regular	54	2026-01-09	155	2
10963	XL	Black	Adults	Regular	83	2026-02-11	155	2
10964	L	Charcoal Grey	Plus Size	Slim	85	2026-01-31	156	9
10965	XL	Charcoal Grey	Plus Size	Slim	25	2026-03-02	156	9
10966	XXL	Charcoal Grey	Plus Size	Slim	63	2026-02-03	156	9
10967	L	White	Plus Size	Slim	45	2026-02-24	156	9
10968	XL	White	Plus Size	Slim	23	2026-03-16	156	9
10969	XXL	White	Plus Size	Slim	40	2026-03-14	156	9
10970	16	Burgundy	Infants	Narrow Fit	97	2026-03-14	157	8
10971	17	Burgundy	Infants	Narrow Fit	46	2026-03-22	157	8
10972	18	Burgundy	Infants	Narrow Fit	84	2026-02-17	157	8
10973	19	Burgundy	Infants	Narrow Fit	83	2026-03-12	157	8
10974	20	Burgundy	Infants	Narrow Fit	20	2026-02-25	157	8
10975	16	Forest Green	Infants	Narrow Fit	71	2026-03-25	157	8
10976	17	Forest Green	Infants	Narrow Fit	70	2026-02-24	157	8
10977	18	Forest Green	Infants	Narrow Fit	32	2026-01-09	157	8
10978	19	Forest Green	Infants	Narrow Fit	49	2026-03-22	157	8
10979	20	Forest Green	Infants	Narrow Fit	17	2026-01-03	157	8
10980	OS	Royal Blue	One Size	One Size	25	2026-03-13	158	15
10981	OS	Navy Blue	One Size	One Size	31	2026-03-20	158	15
10982	OS	White	One Size	One Size	92	2026-03-20	159	14
10983	OS	Beige	One Size	One Size	69	2026-01-25	159	14
10984	36	White	Women	Wide Fit	41	2026-03-01	160	8
10985	37	White	Women	Wide Fit	30	2026-03-07	160	8
10986	38	White	Women	Wide Fit	15	2026-01-27	160	8
10987	39	White	Women	Wide Fit	85	2026-01-28	160	8
10988	40	White	Women	Wide Fit	23	2026-02-09	160	8
10989	36	Black	Women	Wide Fit	69	2026-02-25	160	8
10990	37	Black	Women	Wide Fit	38	2026-02-04	160	8
10991	38	Black	Women	Wide Fit	24	2026-03-14	160	8
10992	39	Black	Women	Wide Fit	65	2026-02-08	160	8
10993	40	Black	Women	Wide Fit	14	2026-03-21	160	8
10994	XXS	Black	Kids	Slim	92	2026-02-18	161	4
10995	XS	Black	Kids	Slim	71	2026-03-18	161	4
10996	S	Black	Kids	Slim	95	2026-01-09	161	4
10997	XXS	Beige	Kids	Slim	34	2026-03-09	161	4
10998	XS	Beige	Kids	Slim	75	2026-01-03	161	4
10999	S	Beige	Kids	Slim	12	2026-02-24	161	4
11000	OS	White	One Size	One Size	46	2026-03-28	162	15
11001	OS	Royal Blue	One Size	One Size	48	2026-03-09	162	15
11002	XXS	Black	Kids	Oversized	73	2026-01-27	163	2
11003	XS	Black	Kids	Oversized	79	2026-03-19	163	2
11004	S	Black	Kids	Oversized	55	2026-02-02	163	2
11005	XXS	Burgundy	Kids	Oversized	92	2026-02-22	163	2
11006	XS	Burgundy	Kids	Oversized	16	2026-02-22	163	2
11007	S	Burgundy	Kids	Oversized	14	2026-01-08	163	2
11008	S	Burgundy	Maternity	Regular	71	2026-01-02	164	1
11009	M	Burgundy	Maternity	Regular	26	2026-01-28	164	1
11010	L	Burgundy	Maternity	Regular	50	2026-02-25	164	1
11011	XL	Burgundy	Maternity	Regular	17	2026-02-22	164	1
11012	S	White	Maternity	Regular	88	2026-01-30	164	1
11013	M	White	Maternity	Regular	32	2026-01-17	164	1
11014	L	White	Maternity	Regular	46	2026-03-11	164	1
11015	XL	White	Maternity	Regular	50	2026-03-16	164	1
11016	XXS	Beige	Kids	Oversized	19	2026-03-06	165	13
11017	XS	Beige	Kids	Oversized	38	2026-01-15	165	13
11018	S	Beige	Kids	Oversized	40	2026-02-22	165	13
11019	XXS	Royal Blue	Kids	Oversized	84	2026-01-02	165	13
11020	XS	Royal Blue	Kids	Oversized	49	2026-03-26	165	13
11021	S	Royal Blue	Kids	Oversized	98	2026-03-13	165	13
11022	XXS	Royal Blue	Kids	Slim	12	2026-02-13	166	5
11023	XS	Royal Blue	Kids	Slim	77	2026-03-17	166	5
11024	S	Royal Blue	Kids	Slim	71	2026-01-21	166	5
11025	XXS	Forest Green	Kids	Slim	36	2026-01-06	166	5
11026	XS	Forest Green	Kids	Slim	86	2026-02-27	166	5
11027	S	Forest Green	Kids	Slim	67	2026-01-26	166	5
11028	S	Black	Adults	Oversized	20	2026-02-26	167	13
11029	M	Black	Adults	Oversized	45	2026-01-20	167	13
11030	L	Black	Adults	Oversized	84	2026-01-06	167	13
11031	XL	Black	Adults	Oversized	22	2026-02-03	167	13
11032	S	White	Adults	Oversized	25	2026-02-18	167	13
11033	M	White	Adults	Oversized	21	2026-01-01	167	13
11034	L	White	Adults	Oversized	73	2026-03-12	167	13
11035	XL	White	Adults	Oversized	83	2026-01-10	167	13
11036	36	Beige	Women	Standard Fit	36	2026-01-04	168	8
11037	37	Beige	Women	Standard Fit	72	2026-01-20	168	8
11038	38	Beige	Women	Standard Fit	38	2026-01-20	168	8
11039	39	Beige	Women	Standard Fit	43	2026-02-09	168	8
11040	40	Beige	Women	Standard Fit	68	2026-02-14	168	8
11041	36	Burgundy	Women	Standard Fit	48	2026-03-20	168	8
11042	37	Burgundy	Women	Standard Fit	24	2026-03-16	168	8
11043	38	Burgundy	Women	Standard Fit	18	2026-02-15	168	8
11044	39	Burgundy	Women	Standard Fit	86	2026-02-12	168	8
11045	40	Burgundy	Women	Standard Fit	27	2026-02-20	168	8
11046	S	Charcoal Grey	Maternity	Regular	98	2026-03-01	169	4
11047	M	Charcoal Grey	Maternity	Regular	52	2026-02-11	169	4
11048	L	Charcoal Grey	Maternity	Regular	68	2026-01-18	169	4
11049	XL	Charcoal Grey	Maternity	Regular	59	2026-02-28	169	4
11050	S	White	Maternity	Regular	93	2026-02-27	169	4
11051	M	White	Maternity	Regular	65	2026-02-28	169	4
11052	L	White	Maternity	Regular	61	2026-01-21	169	4
11053	XL	White	Maternity	Regular	85	2026-01-18	169	4
11054	S	Beige	Adults	Regular	79	2026-03-08	170	3
11055	M	Beige	Adults	Regular	59	2026-02-03	170	3
11056	L	Beige	Adults	Regular	85	2026-03-21	170	3
11057	XL	Beige	Adults	Regular	28	2026-02-20	170	3
11058	S	Black	Adults	Regular	42	2026-02-14	170	3
11059	M	Black	Adults	Regular	72	2026-02-16	170	3
11060	L	Black	Adults	Regular	95	2026-02-27	170	3
11061	XL	Black	Adults	Regular	85	2026-01-23	170	3
11062	S	Navy Blue	Unisex	Oversized	97	2026-01-03	171	9
11063	M	Navy Blue	Unisex	Oversized	80	2026-01-20	171	9
11064	L	Navy Blue	Unisex	Oversized	87	2026-02-12	171	9
11065	XL	Navy Blue	Unisex	Oversized	80	2026-02-04	171	9
11066	S	Forest Green	Unisex	Oversized	59	2026-01-19	171	9
11067	M	Forest Green	Unisex	Oversized	22	2026-03-20	171	9
11068	L	Forest Green	Unisex	Oversized	10	2026-01-08	171	9
11069	XL	Forest Green	Unisex	Oversized	100	2026-01-13	171	9
11070	S	Charcoal Grey	Adults	Slim	78	2026-03-12	172	9
11071	M	Charcoal Grey	Adults	Slim	28	2026-02-10	172	9
11072	L	Charcoal Grey	Adults	Slim	65	2026-03-14	172	9
11073	XL	Charcoal Grey	Adults	Slim	75	2026-01-22	172	9
11074	S	Forest Green	Adults	Slim	93	2026-02-10	172	9
11075	M	Forest Green	Adults	Slim	53	2026-01-18	172	9
11076	L	Forest Green	Adults	Slim	54	2026-03-07	172	9
11077	XL	Forest Green	Adults	Slim	67	2026-03-08	172	9
11078	S	Royal Blue	Unisex	Slim	65	2026-01-30	173	13
11079	M	Royal Blue	Unisex	Slim	75	2026-02-27	173	13
11080	L	Royal Blue	Unisex	Slim	88	2026-03-17	173	13
11081	XL	Royal Blue	Unisex	Slim	28	2026-03-14	173	13
11082	S	Charcoal Grey	Unisex	Slim	54	2026-03-05	173	13
11083	M	Charcoal Grey	Unisex	Slim	80	2026-02-15	173	13
11084	L	Charcoal Grey	Unisex	Slim	33	2026-03-08	173	13
11085	XL	Charcoal Grey	Unisex	Slim	14	2026-01-06	173	13
11086	S	Burgundy	Adults	Oversized	45	2026-03-05	174	9
11087	M	Burgundy	Adults	Oversized	44	2026-03-18	174	9
11088	L	Burgundy	Adults	Oversized	42	2026-01-05	174	9
11089	XL	Burgundy	Adults	Oversized	60	2026-02-24	174	9
11090	S	Forest Green	Adults	Oversized	29	2026-02-25	174	9
11091	M	Forest Green	Adults	Oversized	61	2026-02-19	174	9
11092	L	Forest Green	Adults	Oversized	31	2026-01-04	174	9
11093	XL	Forest Green	Adults	Oversized	96	2026-01-07	174	9
11094	S	White	Adults	Regular	13	2026-03-07	175	7
11095	M	White	Adults	Regular	97	2026-02-09	175	7
11096	L	White	Adults	Regular	75	2026-03-14	175	7
11097	XL	White	Adults	Regular	26	2026-02-09	175	7
11098	S	Black	Adults	Regular	92	2026-01-14	175	7
11099	M	Black	Adults	Regular	49	2026-01-04	175	7
11100	L	Black	Adults	Regular	44	2026-03-16	175	7
11101	XL	Black	Adults	Regular	19	2026-02-23	175	7
11102	S	Royal Blue	Adults	Regular	11	2026-03-22	176	13
11103	M	Royal Blue	Adults	Regular	13	2026-02-04	176	13
11104	L	Royal Blue	Adults	Regular	86	2026-01-06	176	13
11105	XL	Royal Blue	Adults	Regular	80	2026-02-02	176	13
11106	S	Charcoal Grey	Adults	Regular	53	2026-02-12	176	13
11107	M	Charcoal Grey	Adults	Regular	75	2026-02-04	176	13
11108	L	Charcoal Grey	Adults	Regular	79	2026-01-26	176	13
11109	XL	Charcoal Grey	Adults	Regular	93	2026-03-12	176	13
11110	OS	Charcoal Grey	One Size	One Size	12	2026-01-08	177	15
11111	OS	Beige	One Size	One Size	65	2026-02-21	177	15
11112	36	Navy Blue	Women	Wide Fit	29	2026-02-11	178	8
11113	37	Navy Blue	Women	Wide Fit	65	2026-01-24	178	8
11114	38	Navy Blue	Women	Wide Fit	17	2026-01-07	178	8
11115	39	Navy Blue	Women	Wide Fit	13	2026-03-10	178	8
11116	40	Navy Blue	Women	Wide Fit	17	2026-01-25	178	8
11117	36	Burgundy	Women	Wide Fit	18	2026-03-20	178	8
11118	37	Burgundy	Women	Wide Fit	43	2026-02-08	178	8
11119	38	Burgundy	Women	Wide Fit	40	2026-01-04	178	8
11120	39	Burgundy	Women	Wide Fit	52	2026-03-16	178	8
11121	40	Burgundy	Women	Wide Fit	39	2026-03-22	178	8
11122	S	Royal Blue	Adults	Oversized	47	2026-01-26	179	7
11123	M	Royal Blue	Adults	Oversized	15	2026-01-09	179	7
11124	L	Royal Blue	Adults	Oversized	13	2026-03-16	179	7
11125	XL	Royal Blue	Adults	Oversized	44	2026-01-20	179	7
11126	S	Charcoal Grey	Adults	Oversized	76	2026-03-28	179	7
11127	M	Charcoal Grey	Adults	Oversized	93	2026-03-13	179	7
11128	L	Charcoal Grey	Adults	Oversized	51	2026-03-23	179	7
11129	XL	Charcoal Grey	Adults	Oversized	57	2026-02-23	179	7
11130	S	Burgundy	Unisex	Regular	25	2026-03-12	180	6
11131	M	Burgundy	Unisex	Regular	51	2026-02-07	180	6
11132	L	Burgundy	Unisex	Regular	43	2026-03-23	180	6
11133	XL	Burgundy	Unisex	Regular	69	2026-02-26	180	6
11134	S	Forest Green	Unisex	Regular	86	2026-03-28	180	6
11135	M	Forest Green	Unisex	Regular	78	2026-01-14	180	6
11136	L	Forest Green	Unisex	Regular	78	2026-01-12	180	6
11137	XL	Forest Green	Unisex	Regular	36	2026-01-19	180	6
11138	L	Black	Plus Size	Slim	84	2026-02-04	181	12
11139	XL	Black	Plus Size	Slim	10	2026-02-01	181	12
11140	XXL	Black	Plus Size	Slim	46	2026-02-13	181	12
11141	L	Charcoal Grey	Plus Size	Slim	52	2026-03-24	181	12
11142	XL	Charcoal Grey	Plus Size	Slim	64	2026-03-27	181	12
11143	XXL	Charcoal Grey	Plus Size	Slim	82	2026-03-19	181	12
11144	OS	Black	One Size	One Size	59	2026-03-13	182	15
11145	OS	White	One Size	One Size	64	2026-02-11	182	15
11146	S	Charcoal Grey	Adults	Oversized	47	2026-02-06	183	6
11147	M	Charcoal Grey	Adults	Oversized	49	2026-03-26	183	6
11148	L	Charcoal Grey	Adults	Oversized	23	2026-02-06	183	6
11149	XL	Charcoal Grey	Adults	Oversized	11	2026-03-05	183	6
11150	S	Beige	Adults	Oversized	99	2026-01-24	183	6
11151	M	Beige	Adults	Oversized	23	2026-02-23	183	6
11152	L	Beige	Adults	Oversized	87	2026-03-18	183	6
11153	XL	Beige	Adults	Oversized	58	2026-01-26	183	6
11154	S	Navy Blue	Unisex	Regular	83	2026-01-16	184	4
11155	M	Navy Blue	Unisex	Regular	73	2026-01-11	184	4
11156	L	Navy Blue	Unisex	Regular	94	2026-02-06	184	4
11157	XL	Navy Blue	Unisex	Regular	52	2026-02-17	184	4
11158	S	White	Unisex	Regular	99	2026-02-15	184	4
11159	M	White	Unisex	Regular	84	2026-03-22	184	4
11160	L	White	Unisex	Regular	93	2026-03-23	184	4
11161	XL	White	Unisex	Regular	87	2026-03-01	184	4
11162	S	Navy Blue	Maternity	Slim	28	2026-03-22	185	12
11163	M	Navy Blue	Maternity	Slim	48	2026-01-29	185	12
11164	L	Navy Blue	Maternity	Slim	33	2026-01-07	185	12
11165	XL	Navy Blue	Maternity	Slim	69	2026-03-10	185	12
11166	S	Charcoal Grey	Maternity	Slim	22	2026-02-26	185	12
11167	M	Charcoal Grey	Maternity	Slim	37	2026-01-20	185	12
11168	L	Charcoal Grey	Maternity	Slim	64	2026-01-18	185	12
11169	XL	Charcoal Grey	Maternity	Slim	23	2026-01-01	185	12
11170	L	Black	Plus Size	Slim	20	2026-03-16	186	10
11171	XL	Black	Plus Size	Slim	73	2026-03-20	186	10
11172	XXL	Black	Plus Size	Slim	81	2026-02-27	186	10
11173	L	White	Plus Size	Slim	43	2026-01-13	186	10
11174	XL	White	Plus Size	Slim	42	2026-02-22	186	10
11175	XXL	White	Plus Size	Slim	96	2026-01-09	186	10
11176	S	Navy Blue	Adults	Regular	73	2026-02-04	187	1
11177	M	Navy Blue	Adults	Regular	78	2026-02-06	187	1
11178	L	Navy Blue	Adults	Regular	78	2026-01-22	187	1
11179	XL	Navy Blue	Adults	Regular	98	2026-03-01	187	1
11180	S	Burgundy	Adults	Regular	87	2026-03-21	187	1
11181	M	Burgundy	Adults	Regular	65	2026-03-23	187	1
11182	L	Burgundy	Adults	Regular	44	2026-01-06	187	1
11183	XL	Burgundy	Adults	Regular	37	2026-03-11	187	1
11184	S	Black	Unisex	Slim	30	2026-03-02	188	5
11185	M	Black	Unisex	Slim	53	2026-03-15	188	5
11186	L	Black	Unisex	Slim	67	2026-01-09	188	5
11187	XL	Black	Unisex	Slim	56	2026-01-26	188	5
11188	S	Royal Blue	Unisex	Slim	97	2026-03-04	188	5
11189	M	Royal Blue	Unisex	Slim	85	2026-01-27	188	5
11190	L	Royal Blue	Unisex	Slim	65	2026-03-15	188	5
11191	XL	Royal Blue	Unisex	Slim	99	2026-02-04	188	5
11192	S	Forest Green	Maternity	Slim	48	2026-02-20	189	5
11193	M	Forest Green	Maternity	Slim	100	2026-03-05	189	5
11194	L	Forest Green	Maternity	Slim	40	2026-03-08	189	5
11195	XL	Forest Green	Maternity	Slim	79	2026-02-07	189	5
11196	S	Beige	Maternity	Slim	88	2026-03-20	189	5
11197	M	Beige	Maternity	Slim	78	2026-01-14	189	5
11198	L	Beige	Maternity	Slim	93	2026-03-16	189	5
11199	XL	Beige	Maternity	Slim	91	2026-01-14	189	5
11200	S	Black	Unisex	Slim	87	2026-03-01	190	2
11201	M	Black	Unisex	Slim	68	2026-01-18	190	2
11202	L	Black	Unisex	Slim	56	2026-01-05	190	2
11203	XL	Black	Unisex	Slim	89	2026-02-12	190	2
11204	S	Royal Blue	Unisex	Slim	98	2026-02-15	190	2
11205	M	Royal Blue	Unisex	Slim	77	2026-01-20	190	2
11206	L	Royal Blue	Unisex	Slim	63	2026-02-20	190	2
11207	XL	Royal Blue	Unisex	Slim	56	2026-01-03	190	2
11208	L	Burgundy	Plus Size	Slim	99	2026-03-20	191	4
11209	XL	Burgundy	Plus Size	Slim	66	2026-03-26	191	4
11210	XXL	Burgundy	Plus Size	Slim	29	2026-01-06	191	4
11211	L	Royal Blue	Plus Size	Slim	19	2026-01-07	191	4
11212	XL	Royal Blue	Plus Size	Slim	60	2026-03-03	191	4
11213	XXL	Royal Blue	Plus Size	Slim	60	2026-01-31	191	4
11214	S	Burgundy	Maternity	Slim	88	2026-01-08	192	13
11215	M	Burgundy	Maternity	Slim	57	2026-01-01	192	13
11216	L	Burgundy	Maternity	Slim	20	2026-01-08	192	13
11217	XL	Burgundy	Maternity	Slim	38	2026-03-27	192	13
11218	S	Beige	Maternity	Slim	67	2026-01-17	192	13
11219	M	Beige	Maternity	Slim	77	2026-01-15	192	13
11220	L	Beige	Maternity	Slim	29	2026-02-25	192	13
11221	XL	Beige	Maternity	Slim	70	2026-01-30	192	13
11222	XXS	White	Kids	Regular	29	2026-03-24	193	10
11223	XS	White	Kids	Regular	17	2026-02-21	193	10
11224	S	White	Kids	Regular	84	2026-03-26	193	10
11225	XXS	Navy Blue	Kids	Regular	58	2026-01-06	193	10
11226	XS	Navy Blue	Kids	Regular	50	2026-01-15	193	10
11227	S	Navy Blue	Kids	Regular	64	2026-02-19	193	10
11228	OS	Burgundy	One Size	One Size	44	2026-02-23	194	15
11229	OS	Navy Blue	One Size	One Size	40	2026-02-24	194	15
11230	S	Forest Green	Unisex	Regular	83	2026-01-17	195	12
11231	M	Forest Green	Unisex	Regular	41	2026-01-01	195	12
11232	L	Forest Green	Unisex	Regular	58	2026-02-25	195	12
11233	XL	Forest Green	Unisex	Regular	53	2026-01-14	195	12
11234	S	Beige	Unisex	Regular	42	2026-02-22	195	12
11235	M	Beige	Unisex	Regular	55	2026-02-24	195	12
11236	L	Beige	Unisex	Regular	69	2026-01-17	195	12
11237	XL	Beige	Unisex	Regular	58	2026-03-19	195	12
11238	L	Royal Blue	Plus Size	Slim	72	2026-01-31	196	13
11239	XL	Royal Blue	Plus Size	Slim	92	2026-02-26	196	13
11240	XXL	Royal Blue	Plus Size	Slim	36	2026-01-24	196	13
11241	L	Burgundy	Plus Size	Slim	16	2026-01-16	196	13
11242	XL	Burgundy	Plus Size	Slim	93	2026-03-28	196	13
11243	XXL	Burgundy	Plus Size	Slim	74	2026-01-21	196	13
11244	L	Burgundy	Plus Size	Slim	42	2026-03-11	197	7
11245	XL	Burgundy	Plus Size	Slim	13	2026-01-10	197	7
11246	XXL	Burgundy	Plus Size	Slim	34	2026-03-28	197	7
11247	L	Black	Plus Size	Slim	60	2026-02-25	197	7
11248	XL	Black	Plus Size	Slim	54	2026-03-06	197	7
11249	XXL	Black	Plus Size	Slim	49	2026-01-25	197	7
11250	OS	Burgundy	One Size	One Size	28	2026-01-24	198	14
11251	OS	Charcoal Grey	One Size	One Size	56	2026-01-24	198	14
11252	OS	Royal Blue	One Size	One Size	81	2026-03-05	199	9
11253	OS	Burgundy	One Size	One Size	25	2026-02-19	199	9
11254	L	White	Plus Size	Slim	68	2026-01-06	200	7
11255	XL	White	Plus Size	Slim	18	2026-02-13	200	7
11256	XXL	White	Plus Size	Slim	84	2026-01-02	200	7
11257	L	Forest Green	Plus Size	Slim	96	2026-03-27	200	7
11258	XL	Forest Green	Plus Size	Slim	76	2026-01-03	200	7
11259	XXL	Forest Green	Plus Size	Slim	21	2026-03-19	200	7
11260	XXS	Beige	Kids	Regular	46	2026-01-06	201	1
11261	XS	Beige	Kids	Regular	25	2026-01-29	201	1
11262	S	Beige	Kids	Regular	13	2026-02-24	201	1
11263	XXS	Charcoal Grey	Kids	Regular	92	2026-01-16	201	1
11264	XS	Charcoal Grey	Kids	Regular	40	2026-03-14	201	1
11265	S	Charcoal Grey	Kids	Regular	18	2026-02-07	201	1
11266	XXS	Forest Green	Kids	Regular	90	2026-01-18	202	11
11267	XS	Forest Green	Kids	Regular	14	2026-02-26	202	11
11268	S	Forest Green	Kids	Regular	33	2026-01-07	202	11
11269	XXS	Charcoal Grey	Kids	Regular	44	2026-01-18	202	11
11270	XS	Charcoal Grey	Kids	Regular	57	2026-02-14	202	11
11271	S	Charcoal Grey	Kids	Regular	85	2026-03-15	202	11
11272	XXS	Charcoal Grey	Kids	Regular	45	2026-01-22	203	9
11273	XS	Charcoal Grey	Kids	Regular	12	2026-03-21	203	9
11274	S	Charcoal Grey	Kids	Regular	61	2026-03-07	203	9
11275	XXS	Burgundy	Kids	Regular	72	2026-02-10	203	9
11276	XS	Burgundy	Kids	Regular	24	2026-01-31	203	9
11277	S	Burgundy	Kids	Regular	99	2026-02-21	203	9
11278	OS	Forest Green	One Size	One Size	93	2026-02-07	204	14
11279	OS	Burgundy	One Size	One Size	25	2026-03-02	204	14
11280	OS	Navy Blue	One Size	One Size	80	2026-02-23	205	15
11281	OS	Charcoal Grey	One Size	One Size	81	2026-01-15	205	15
11282	XXS	Forest Green	Kids	Regular	10	2026-01-12	206	11
11283	XS	Forest Green	Kids	Regular	28	2026-02-09	206	11
11284	S	Forest Green	Kids	Regular	78	2026-02-27	206	11
11285	XXS	Royal Blue	Kids	Regular	52	2026-02-06	206	11
11286	XS	Royal Blue	Kids	Regular	48	2026-03-09	206	11
11287	S	Royal Blue	Kids	Regular	80	2026-03-03	206	11
11288	OS	Navy Blue	One Size	One Size	58	2026-01-30	207	15
11289	OS	Charcoal Grey	One Size	One Size	33	2026-03-16	207	15
11290	OS	Royal Blue	One Size	One Size	83	2026-02-24	208	14
11291	OS	Black	One Size	One Size	100	2026-01-19	208	14
11292	L	White	Plus Size	Oversized	68	2026-03-27	209	9
11293	XL	White	Plus Size	Oversized	15	2026-03-19	209	9
11294	XXL	White	Plus Size	Oversized	93	2026-03-03	209	9
11295	L	Forest Green	Plus Size	Oversized	48	2026-01-15	209	9
11296	XL	Forest Green	Plus Size	Oversized	69	2026-02-24	209	9
11297	XXL	Forest Green	Plus Size	Oversized	61	2026-02-23	209	9
11298	XXS	Beige	Kids	Oversized	17	2026-01-31	210	3
11299	XS	Beige	Kids	Oversized	28	2026-01-28	210	3
11300	S	Beige	Kids	Oversized	61	2026-02-25	210	3
11301	XXS	Royal Blue	Kids	Oversized	49	2026-02-06	210	3
11302	XS	Royal Blue	Kids	Oversized	70	2026-02-08	210	3
11303	S	Royal Blue	Kids	Oversized	73	2026-01-03	210	3
11304	S	Black	Maternity	Slim	13	2026-01-25	211	3
11305	M	Black	Maternity	Slim	83	2026-02-05	211	3
11306	L	Black	Maternity	Slim	91	2026-02-16	211	3
11307	XL	Black	Maternity	Slim	83	2026-03-13	211	3
11308	S	Forest Green	Maternity	Slim	22	2026-03-28	211	3
11309	M	Forest Green	Maternity	Slim	17	2026-03-10	211	3
11310	L	Forest Green	Maternity	Slim	23	2026-02-16	211	3
11311	XL	Forest Green	Maternity	Slim	66	2026-02-28	211	3
11312	XXS	Black	Kids	Regular	29	2026-01-03	212	6
11313	XS	Black	Kids	Regular	55	2026-02-27	212	6
11314	S	Black	Kids	Regular	34	2026-01-21	212	6
11315	XXS	Royal Blue	Kids	Regular	70	2026-02-05	212	6
11316	XS	Royal Blue	Kids	Regular	31	2026-03-14	212	6
11317	S	Royal Blue	Kids	Regular	34	2026-03-16	212	6
11318	S	White	Adults	Regular	75	2026-02-18	213	2
11319	M	White	Adults	Regular	23	2026-02-09	213	2
11320	L	White	Adults	Regular	49	2026-02-04	213	2
11321	XL	White	Adults	Regular	95	2026-01-18	213	2
11322	S	Forest Green	Adults	Regular	68	2026-02-11	213	2
11323	M	Forest Green	Adults	Regular	75	2026-03-07	213	2
11324	L	Forest Green	Adults	Regular	73	2026-03-28	213	2
11325	XL	Forest Green	Adults	Regular	94	2026-01-19	213	2
11326	40	Forest Green	Men	Narrow Fit	23	2026-01-23	214	8
11327	41	Forest Green	Men	Narrow Fit	88	2026-02-02	214	8
11328	42	Forest Green	Men	Narrow Fit	32	2026-01-03	214	8
11329	43	Forest Green	Men	Narrow Fit	86	2026-03-25	214	8
11330	44	Forest Green	Men	Narrow Fit	77	2026-03-11	214	8
11331	40	Black	Men	Narrow Fit	99	2026-03-04	214	8
11332	41	Black	Men	Narrow Fit	28	2026-02-01	214	8
11333	42	Black	Men	Narrow Fit	62	2026-01-18	214	8
11334	43	Black	Men	Narrow Fit	93	2026-02-24	214	8
11335	44	Black	Men	Narrow Fit	13	2026-01-26	214	8
11336	S	White	Maternity	Oversized	20	2026-01-13	215	10
11337	M	White	Maternity	Oversized	98	2026-02-22	215	10
11338	L	White	Maternity	Oversized	81	2026-01-23	215	10
11339	XL	White	Maternity	Oversized	66	2026-02-28	215	10
11340	S	Forest Green	Maternity	Oversized	11	2026-02-13	215	10
11341	M	Forest Green	Maternity	Oversized	61	2026-01-12	215	10
11342	L	Forest Green	Maternity	Oversized	93	2026-02-17	215	10
11343	XL	Forest Green	Maternity	Oversized	87	2026-03-02	215	10
11344	S	Royal Blue	Unisex	Slim	46	2026-03-27	216	1
11345	M	Royal Blue	Unisex	Slim	92	2026-02-23	216	1
11346	L	Royal Blue	Unisex	Slim	45	2026-02-15	216	1
11347	XL	Royal Blue	Unisex	Slim	21	2026-01-12	216	1
11348	S	Beige	Unisex	Slim	47	2026-03-22	216	1
11349	M	Beige	Unisex	Slim	53	2026-02-09	216	1
11350	L	Beige	Unisex	Slim	23	2026-01-07	216	1
11351	XL	Beige	Unisex	Slim	13	2026-02-08	216	1
11352	S	Royal Blue	Maternity	Regular	22	2026-03-24	217	5
11353	M	Royal Blue	Maternity	Regular	39	2026-02-05	217	5
11354	L	Royal Blue	Maternity	Regular	36	2026-03-14	217	5
11355	XL	Royal Blue	Maternity	Regular	90	2026-02-08	217	5
11356	S	Burgundy	Maternity	Regular	43	2026-03-23	217	5
11357	M	Burgundy	Maternity	Regular	31	2026-03-02	217	5
11358	L	Burgundy	Maternity	Regular	94	2026-01-11	217	5
11359	XL	Burgundy	Maternity	Regular	55	2026-02-21	217	5
11360	L	White	Plus Size	Regular	46	2026-01-27	218	4
11361	XL	White	Plus Size	Regular	62	2026-03-13	218	4
11362	XXL	White	Plus Size	Regular	23	2026-02-06	218	4
11363	L	Royal Blue	Plus Size	Regular	28	2026-03-17	218	4
11364	XL	Royal Blue	Plus Size	Regular	59	2026-01-31	218	4
11365	XXL	Royal Blue	Plus Size	Regular	91	2026-03-27	218	4
11366	XXS	Burgundy	Kids	Regular	42	2026-01-25	219	11
11367	XS	Burgundy	Kids	Regular	43	2026-01-18	219	11
11368	S	Burgundy	Kids	Regular	71	2026-03-17	219	11
11369	XXS	Navy Blue	Kids	Regular	15	2026-01-07	219	11
11370	XS	Navy Blue	Kids	Regular	92	2026-03-03	219	11
11371	S	Navy Blue	Kids	Regular	60	2026-01-14	219	11
11372	S	Forest Green	Unisex	Regular	44	2026-02-20	220	4
11373	M	Forest Green	Unisex	Regular	32	2026-01-06	220	4
11374	L	Forest Green	Unisex	Regular	84	2026-03-19	220	4
11375	XL	Forest Green	Unisex	Regular	57	2026-03-05	220	4
11376	S	Black	Unisex	Regular	16	2026-01-13	220	4
11377	M	Black	Unisex	Regular	81	2026-03-19	220	4
11378	L	Black	Unisex	Regular	98	2026-01-03	220	4
11379	XL	Black	Unisex	Regular	98	2026-01-09	220	4
11380	S	White	Adults	Slim	33	2026-01-21	221	10
11381	M	White	Adults	Slim	34	2026-01-25	221	10
11382	L	White	Adults	Slim	90	2026-02-26	221	10
11383	XL	White	Adults	Slim	83	2026-01-12	221	10
11384	S	Black	Adults	Slim	87	2026-02-22	221	10
11385	M	Black	Adults	Slim	87	2026-03-08	221	10
11386	L	Black	Adults	Slim	18	2026-01-11	221	10
11387	XL	Black	Adults	Slim	81	2026-02-04	221	10
11388	XXS	Royal Blue	Kids	Slim	92	2026-03-01	222	1
11389	XS	Royal Blue	Kids	Slim	65	2026-02-07	222	1
11390	S	Royal Blue	Kids	Slim	91	2026-03-09	222	1
11391	XXS	Beige	Kids	Slim	70	2026-02-05	222	1
11392	XS	Beige	Kids	Slim	72	2026-02-26	222	1
11393	S	Beige	Kids	Slim	47	2026-01-29	222	1
11394	S	Forest Green	Maternity	Oversized	56	2026-03-12	223	4
11395	M	Forest Green	Maternity	Oversized	94	2026-03-06	223	4
11396	L	Forest Green	Maternity	Oversized	98	2026-01-12	223	4
11397	XL	Forest Green	Maternity	Oversized	28	2026-02-24	223	4
11398	S	Beige	Maternity	Oversized	49	2026-01-21	223	4
11399	M	Beige	Maternity	Oversized	44	2026-03-11	223	4
11400	L	Beige	Maternity	Oversized	11	2026-02-16	223	4
11401	XL	Beige	Maternity	Oversized	30	2026-02-05	223	4
11402	OS	Black	One Size	One Size	20	2026-03-18	224	9
11403	OS	White	One Size	One Size	93	2026-01-29	224	9
11404	S	Black	Maternity	Regular	42	2026-01-21	225	12
11405	M	Black	Maternity	Regular	32	2026-03-22	225	12
11406	L	Black	Maternity	Regular	66	2026-01-05	225	12
11407	XL	Black	Maternity	Regular	58	2026-03-28	225	12
11408	S	Burgundy	Maternity	Regular	88	2026-01-01	225	12
11409	M	Burgundy	Maternity	Regular	100	2026-03-28	225	12
11410	L	Burgundy	Maternity	Regular	58	2026-01-16	225	12
11411	XL	Burgundy	Maternity	Regular	10	2026-03-21	225	12
11412	OS	Forest Green	One Size	One Size	91	2026-03-26	226	9
11413	OS	Charcoal Grey	One Size	One Size	69	2026-01-03	226	9
11414	S	White	Unisex	Regular	60	2026-01-07	227	1
11415	M	White	Unisex	Regular	54	2026-01-30	227	1
11416	L	White	Unisex	Regular	18	2026-02-18	227	1
11417	XL	White	Unisex	Regular	59	2026-01-02	227	1
11418	S	Black	Unisex	Regular	95	2026-03-19	227	1
11419	M	Black	Unisex	Regular	70	2026-02-19	227	1
11420	L	Black	Unisex	Regular	89	2026-03-05	227	1
11421	XL	Black	Unisex	Regular	70	2026-01-13	227	1
11422	S	Black	Maternity	Slim	47	2026-02-07	228	6
11423	M	Black	Maternity	Slim	59	2026-03-10	228	6
11424	L	Black	Maternity	Slim	28	2026-01-02	228	6
11425	XL	Black	Maternity	Slim	25	2026-03-05	228	6
11426	S	White	Maternity	Slim	81	2026-03-13	228	6
11427	M	White	Maternity	Slim	52	2026-01-28	228	6
11428	L	White	Maternity	Slim	63	2026-01-29	228	6
11429	XL	White	Maternity	Slim	51	2026-03-26	228	6
11430	L	Charcoal Grey	Plus Size	Regular	55	2026-03-09	229	1
11431	XL	Charcoal Grey	Plus Size	Regular	75	2026-03-10	229	1
11432	XXL	Charcoal Grey	Plus Size	Regular	65	2026-01-15	229	1
11433	L	Burgundy	Plus Size	Regular	66	2026-01-25	229	1
11434	XL	Burgundy	Plus Size	Regular	90	2026-01-09	229	1
11435	XXL	Burgundy	Plus Size	Regular	55	2026-01-10	229	1
11436	XXS	Forest Green	Kids	Regular	67	2026-01-26	230	11
11437	XS	Forest Green	Kids	Regular	70	2026-02-01	230	11
11438	S	Forest Green	Kids	Regular	22	2026-01-11	230	11
11439	XXS	Burgundy	Kids	Regular	75	2026-01-20	230	11
11440	XS	Burgundy	Kids	Regular	61	2026-02-24	230	11
11441	S	Burgundy	Kids	Regular	85	2026-02-06	230	11
11442	S	Beige	Unisex	Regular	94	2026-02-06	231	5
11443	M	Beige	Unisex	Regular	24	2026-02-24	231	5
11444	L	Beige	Unisex	Regular	47	2026-03-20	231	5
11445	XL	Beige	Unisex	Regular	38	2026-03-13	231	5
11446	S	Black	Unisex	Regular	72	2026-03-05	231	5
11447	M	Black	Unisex	Regular	36	2026-01-13	231	5
11448	L	Black	Unisex	Regular	11	2026-02-21	231	5
11449	XL	Black	Unisex	Regular	13	2026-01-23	231	5
11450	L	Beige	Plus Size	Slim	85	2026-02-03	232	4
11451	XL	Beige	Plus Size	Slim	99	2026-02-21	232	4
11452	XXL	Beige	Plus Size	Slim	73	2026-01-09	232	4
11453	L	Burgundy	Plus Size	Slim	45	2026-02-01	232	4
11454	XL	Burgundy	Plus Size	Slim	80	2026-02-16	232	4
11455	XXL	Burgundy	Plus Size	Slim	35	2026-01-13	232	4
11456	L	Charcoal Grey	Plus Size	Regular	93	2026-03-15	233	3
11457	XL	Charcoal Grey	Plus Size	Regular	10	2026-03-08	233	3
11458	XXL	Charcoal Grey	Plus Size	Regular	46	2026-03-22	233	3
11459	L	Beige	Plus Size	Regular	19	2026-01-07	233	3
11460	XL	Beige	Plus Size	Regular	38	2026-01-08	233	3
11461	XXL	Beige	Plus Size	Regular	28	2026-03-25	233	3
11462	S	White	Maternity	Slim	96	2026-02-23	234	7
11463	M	White	Maternity	Slim	35	2026-03-16	234	7
11464	L	White	Maternity	Slim	18	2026-03-27	234	7
11465	XL	White	Maternity	Slim	38	2026-01-18	234	7
11466	S	Forest Green	Maternity	Slim	65	2026-01-27	234	7
11467	M	Forest Green	Maternity	Slim	85	2026-01-04	234	7
11468	L	Forest Green	Maternity	Slim	54	2026-01-06	234	7
11469	XL	Forest Green	Maternity	Slim	36	2026-02-07	234	7
11470	L	Beige	Plus Size	Slim	100	2026-03-10	235	4
11471	XL	Beige	Plus Size	Slim	74	2026-02-13	235	4
11472	XXL	Beige	Plus Size	Slim	87	2026-01-27	235	4
11473	L	Navy Blue	Plus Size	Slim	92	2026-03-19	235	4
11474	XL	Navy Blue	Plus Size	Slim	13	2026-03-06	235	4
11475	XXL	Navy Blue	Plus Size	Slim	23	2026-01-15	235	4
11476	L	White	Plus Size	Regular	71	2026-02-18	236	7
11477	XL	White	Plus Size	Regular	24	2026-03-27	236	7
11478	XXL	White	Plus Size	Regular	54	2026-01-19	236	7
11479	L	Royal Blue	Plus Size	Regular	51	2026-03-02	236	7
11480	XL	Royal Blue	Plus Size	Regular	49	2026-03-15	236	7
11481	XXL	Royal Blue	Plus Size	Regular	58	2026-02-14	236	7
11482	22	White	Kids	Standard Fit	94	2026-03-15	237	8
11483	23	White	Kids	Standard Fit	43	2026-03-05	237	8
11484	24	White	Kids	Standard Fit	59	2026-02-02	237	8
11485	25	White	Kids	Standard Fit	89	2026-03-10	237	8
11486	26	White	Kids	Standard Fit	95	2026-01-26	237	8
11487	22	Black	Kids	Standard Fit	68	2026-02-24	237	8
11488	23	Black	Kids	Standard Fit	53	2026-03-14	237	8
11489	24	Black	Kids	Standard Fit	62	2026-03-14	237	8
11490	25	Black	Kids	Standard Fit	44	2026-02-03	237	8
11491	26	Black	Kids	Standard Fit	40	2026-03-02	237	8
11492	S	Charcoal Grey	Maternity	Oversized	25	2026-01-02	238	11
11493	M	Charcoal Grey	Maternity	Oversized	87	2026-02-26	238	11
11494	L	Charcoal Grey	Maternity	Oversized	31	2026-01-15	238	11
11495	XL	Charcoal Grey	Maternity	Oversized	65	2026-01-07	238	11
11496	S	Beige	Maternity	Oversized	99	2026-03-05	238	11
11497	M	Beige	Maternity	Oversized	89	2026-02-11	238	11
11498	L	Beige	Maternity	Oversized	81	2026-02-28	238	11
11499	XL	Beige	Maternity	Oversized	75	2026-01-12	238	11
11500	S	Navy Blue	Adults	Slim	36	2026-01-28	239	9
11501	M	Navy Blue	Adults	Slim	29	2026-02-09	239	9
11502	L	Navy Blue	Adults	Slim	89	2026-03-07	239	9
11503	XL	Navy Blue	Adults	Slim	97	2026-01-27	239	9
11504	S	Charcoal Grey	Adults	Slim	84	2026-02-09	239	9
11505	M	Charcoal Grey	Adults	Slim	77	2026-01-14	239	9
11506	L	Charcoal Grey	Adults	Slim	97	2026-02-18	239	9
11507	XL	Charcoal Grey	Adults	Slim	27	2026-02-25	239	9
11508	XXS	Charcoal Grey	Kids	Oversized	58	2026-02-18	240	12
11509	XS	Charcoal Grey	Kids	Oversized	50	2026-01-20	240	12
11510	S	Charcoal Grey	Kids	Oversized	44	2026-01-05	240	12
11511	XXS	Royal Blue	Kids	Oversized	99	2026-02-06	240	12
11512	XS	Royal Blue	Kids	Oversized	87	2026-01-25	240	12
11513	S	Royal Blue	Kids	Oversized	25	2026-03-16	240	12
11514	L	Burgundy	Plus Size	Slim	34	2026-01-14	241	4
11515	XL	Burgundy	Plus Size	Slim	43	2026-03-15	241	4
11516	XXL	Burgundy	Plus Size	Slim	32	2026-03-17	241	4
11517	L	Royal Blue	Plus Size	Slim	43	2026-01-19	241	4
11518	XL	Royal Blue	Plus Size	Slim	47	2026-02-14	241	4
11519	XXL	Royal Blue	Plus Size	Slim	62	2026-02-20	241	4
11520	S	Forest Green	Unisex	Regular	56	2026-01-30	242	10
11521	M	Forest Green	Unisex	Regular	66	2026-02-28	242	10
11522	L	Forest Green	Unisex	Regular	44	2026-02-03	242	10
11523	XL	Forest Green	Unisex	Regular	69	2026-01-02	242	10
11524	S	Burgundy	Unisex	Regular	97	2026-01-21	242	10
11525	M	Burgundy	Unisex	Regular	88	2026-03-27	242	10
11526	L	Burgundy	Unisex	Regular	77	2026-03-02	242	10
11527	XL	Burgundy	Unisex	Regular	78	2026-03-15	242	10
11528	L	White	Plus Size	Slim	71	2026-01-18	243	10
11529	XL	White	Plus Size	Slim	81	2026-02-14	243	10
11530	XXL	White	Plus Size	Slim	70	2026-01-29	243	10
11531	L	Beige	Plus Size	Slim	11	2026-02-15	243	10
11532	XL	Beige	Plus Size	Slim	61	2026-02-20	243	10
11533	XXL	Beige	Plus Size	Slim	36	2026-01-11	243	10
11534	L	Black	Plus Size	Slim	56	2026-03-22	244	13
11535	XL	Black	Plus Size	Slim	37	2026-03-21	244	13
11536	XXL	Black	Plus Size	Slim	52	2026-02-28	244	13
11537	L	Navy Blue	Plus Size	Slim	84	2026-02-08	244	13
11538	XL	Navy Blue	Plus Size	Slim	44	2026-02-10	244	13
11539	XXL	Navy Blue	Plus Size	Slim	42	2026-02-02	244	13
11540	S	Forest Green	Adults	Oversized	57	2026-03-24	245	13
11541	M	Forest Green	Adults	Oversized	14	2026-01-10	245	13
11542	L	Forest Green	Adults	Oversized	78	2026-02-04	245	13
11543	XL	Forest Green	Adults	Oversized	12	2026-02-20	245	13
11544	S	Charcoal Grey	Adults	Oversized	70	2026-02-21	245	13
11545	M	Charcoal Grey	Adults	Oversized	70	2026-01-03	245	13
11546	L	Charcoal Grey	Adults	Oversized	45	2026-03-17	245	13
11547	XL	Charcoal Grey	Adults	Oversized	53	2026-02-27	245	13
11548	S	Black	Unisex	Regular	36	2026-03-05	246	4
11549	M	Black	Unisex	Regular	84	2026-03-04	246	4
11550	L	Black	Unisex	Regular	97	2026-01-17	246	4
11551	XL	Black	Unisex	Regular	27	2026-01-05	246	4
11552	S	White	Unisex	Regular	37	2026-02-05	246	4
11553	M	White	Unisex	Regular	41	2026-03-22	246	4
11554	L	White	Unisex	Regular	61	2026-03-11	246	4
11555	XL	White	Unisex	Regular	62	2026-01-29	246	4
11556	OS	Burgundy	One Size	One Size	73	2026-03-15	247	15
11557	OS	Charcoal Grey	One Size	One Size	16	2026-01-17	247	15
11558	OS	Royal Blue	One Size	One Size	39	2026-01-22	248	15
11559	OS	Beige	One Size	One Size	66	2026-03-09	248	15
11560	S	White	Adults	Oversized	87	2026-01-14	249	10
11561	M	White	Adults	Oversized	37	2026-03-20	249	10
11562	L	White	Adults	Oversized	79	2026-02-26	249	10
11563	XL	White	Adults	Oversized	22	2026-03-26	249	10
11564	S	Navy Blue	Adults	Oversized	42	2026-02-01	249	10
11565	M	Navy Blue	Adults	Oversized	73	2026-03-12	249	10
11566	L	Navy Blue	Adults	Oversized	19	2026-01-12	249	10
11567	XL	Navy Blue	Adults	Oversized	90	2026-03-18	249	10
11568	S	Beige	Adults	Oversized	83	2026-02-19	250	2
11569	M	Beige	Adults	Oversized	91	2026-01-23	250	2
11570	L	Beige	Adults	Oversized	29	2026-01-07	250	2
11571	XL	Beige	Adults	Oversized	29	2026-02-04	250	2
11572	S	Burgundy	Adults	Oversized	52	2026-01-13	250	2
11573	M	Burgundy	Adults	Oversized	83	2026-01-16	250	2
11574	L	Burgundy	Adults	Oversized	32	2026-02-20	250	2
11575	XL	Burgundy	Adults	Oversized	26	2026-03-15	250	2
11576	OS	Royal Blue	One Size	One Size	70	2026-03-09	251	9
11577	OS	Burgundy	One Size	One Size	73	2026-02-05	251	9
11578	S	Forest Green	Adults	Slim	23	2026-03-22	252	7
11579	M	Forest Green	Adults	Slim	36	2026-02-10	252	7
11580	L	Forest Green	Adults	Slim	45	2026-03-28	252	7
11581	XL	Forest Green	Adults	Slim	64	2026-03-13	252	7
11582	S	Navy Blue	Adults	Slim	27	2026-02-06	252	7
11583	M	Navy Blue	Adults	Slim	54	2026-02-18	252	7
11584	L	Navy Blue	Adults	Slim	32	2026-01-02	252	7
11585	XL	Navy Blue	Adults	Slim	31	2026-02-12	252	7
11586	OS	Forest Green	One Size	One Size	50	2026-02-07	253	15
11587	OS	Navy Blue	One Size	One Size	34	2026-02-12	253	15
11588	S	Black	Unisex	Oversized	60	2026-01-12	254	3
11589	M	Black	Unisex	Oversized	98	2026-02-28	254	3
11590	L	Black	Unisex	Oversized	34	2026-01-13	254	3
11591	XL	Black	Unisex	Oversized	88	2026-03-14	254	3
11592	S	Burgundy	Unisex	Oversized	62	2026-01-18	254	3
11593	M	Burgundy	Unisex	Oversized	50	2026-03-18	254	3
11594	L	Burgundy	Unisex	Oversized	58	2026-03-05	254	3
11595	XL	Burgundy	Unisex	Oversized	42	2026-02-09	254	3
11596	S	Royal Blue	Unisex	Slim	75	2026-02-14	255	10
11597	M	Royal Blue	Unisex	Slim	25	2026-01-27	255	10
11598	L	Royal Blue	Unisex	Slim	24	2026-02-13	255	10
11599	XL	Royal Blue	Unisex	Slim	42	2026-03-22	255	10
11600	S	Charcoal Grey	Unisex	Slim	46	2026-02-01	255	10
11601	M	Charcoal Grey	Unisex	Slim	63	2026-02-06	255	10
11602	L	Charcoal Grey	Unisex	Slim	86	2026-02-23	255	10
11603	XL	Charcoal Grey	Unisex	Slim	41	2026-01-28	255	10
11604	XXS	White	Kids	Regular	11	2026-01-25	256	4
11605	XS	White	Kids	Regular	61	2026-01-08	256	4
11606	S	White	Kids	Regular	87	2026-01-07	256	4
11607	XXS	Beige	Kids	Regular	86	2026-03-23	256	4
11608	XS	Beige	Kids	Regular	78	2026-01-14	256	4
11609	S	Beige	Kids	Regular	69	2026-01-02	256	4
11610	OS	Forest Green	One Size	One Size	86	2026-01-16	257	15
11611	OS	Navy Blue	One Size	One Size	55	2026-02-07	257	15
11612	OS	Forest Green	One Size	One Size	16	2026-03-01	258	15
11613	OS	Black	One Size	One Size	57	2026-03-22	258	15
11614	S	Navy Blue	Maternity	Regular	99	2026-03-21	259	4
11615	M	Navy Blue	Maternity	Regular	52	2026-02-15	259	4
11616	L	Navy Blue	Maternity	Regular	66	2026-02-08	259	4
11617	XL	Navy Blue	Maternity	Regular	54	2026-02-16	259	4
11618	S	Black	Maternity	Regular	58	2026-02-28	259	4
11619	M	Black	Maternity	Regular	50	2026-01-20	259	4
11620	L	Black	Maternity	Regular	22	2026-01-11	259	4
11621	XL	Black	Maternity	Regular	50	2026-01-13	259	4
11622	OS	Forest Green	One Size	One Size	27	2026-02-09	260	15
11623	OS	Navy Blue	One Size	One Size	87	2026-02-23	260	15
11624	S	Black	Unisex	Slim	18	2026-01-03	261	6
11625	M	Black	Unisex	Slim	48	2026-01-28	261	6
11626	L	Black	Unisex	Slim	63	2026-03-10	261	6
11627	XL	Black	Unisex	Slim	35	2026-01-05	261	6
11628	S	White	Unisex	Slim	46	2026-01-31	261	6
11629	M	White	Unisex	Slim	16	2026-03-26	261	6
11630	L	White	Unisex	Slim	32	2026-03-01	261	6
11631	XL	White	Unisex	Slim	70	2026-03-01	261	6
11632	S	Charcoal Grey	Maternity	Regular	97	2026-01-22	262	7
11633	M	Charcoal Grey	Maternity	Regular	64	2026-03-16	262	7
11634	L	Charcoal Grey	Maternity	Regular	20	2026-02-07	262	7
11635	XL	Charcoal Grey	Maternity	Regular	18	2026-02-17	262	7
11636	S	White	Maternity	Regular	25	2026-02-16	262	7
11637	M	White	Maternity	Regular	43	2026-02-26	262	7
11638	L	White	Maternity	Regular	73	2026-03-24	262	7
11639	XL	White	Maternity	Regular	50	2026-03-13	262	7
11640	XXS	Burgundy	Kids	Regular	35	2026-01-19	263	4
11641	XS	Burgundy	Kids	Regular	43	2026-01-16	263	4
11642	S	Burgundy	Kids	Regular	11	2026-01-09	263	4
11643	XXS	Forest Green	Kids	Regular	50	2026-03-12	263	4
11644	XS	Forest Green	Kids	Regular	46	2026-03-02	263	4
11645	S	Forest Green	Kids	Regular	88	2026-02-03	263	4
11646	S	White	Maternity	Oversized	13	2026-02-10	264	2
11647	M	White	Maternity	Oversized	27	2026-02-12	264	2
11648	L	White	Maternity	Oversized	11	2026-01-22	264	2
11649	XL	White	Maternity	Oversized	51	2026-02-23	264	2
11650	S	Burgundy	Maternity	Oversized	70	2026-01-04	264	2
11651	M	Burgundy	Maternity	Oversized	83	2026-02-24	264	2
11652	L	Burgundy	Maternity	Oversized	22	2026-02-05	264	2
11653	XL	Burgundy	Maternity	Oversized	32	2026-01-28	264	2
11654	L	Black	Plus Size	Slim	91	2026-02-11	265	5
11655	XL	Black	Plus Size	Slim	47	2026-01-03	265	5
11656	XXL	Black	Plus Size	Slim	99	2026-01-30	265	5
11657	L	Royal Blue	Plus Size	Slim	55	2026-02-13	265	5
11658	XL	Royal Blue	Plus Size	Slim	53	2026-01-22	265	5
11659	XXL	Royal Blue	Plus Size	Slim	21	2026-01-08	265	5
11660	S	Royal Blue	Maternity	Slim	21	2026-03-15	266	12
11661	M	Royal Blue	Maternity	Slim	42	2026-02-26	266	12
11662	L	Royal Blue	Maternity	Slim	53	2026-01-11	266	12
11663	XL	Royal Blue	Maternity	Slim	85	2026-01-08	266	12
11664	S	Forest Green	Maternity	Slim	62	2026-01-28	266	12
11665	M	Forest Green	Maternity	Slim	10	2026-02-04	266	12
11666	L	Forest Green	Maternity	Slim	26	2026-03-05	266	12
11667	XL	Forest Green	Maternity	Slim	21	2026-01-05	266	12
11668	S	Beige	Adults	Slim	27	2026-02-11	267	12
11669	M	Beige	Adults	Slim	38	2026-03-16	267	12
11670	L	Beige	Adults	Slim	35	2026-01-12	267	12
11671	XL	Beige	Adults	Slim	49	2026-02-04	267	12
11672	S	Black	Adults	Slim	69	2026-01-06	267	12
11673	M	Black	Adults	Slim	54	2026-02-06	267	12
11674	L	Black	Adults	Slim	79	2026-03-12	267	12
11675	XL	Black	Adults	Slim	31	2026-03-17	267	12
11676	S	Burgundy	Adults	Regular	47	2026-03-13	268	1
11677	M	Burgundy	Adults	Regular	60	2026-01-30	268	1
11678	L	Burgundy	Adults	Regular	23	2026-03-03	268	1
11679	XL	Burgundy	Adults	Regular	85	2026-02-02	268	1
11680	S	Navy Blue	Adults	Regular	72	2026-03-25	268	1
11681	M	Navy Blue	Adults	Regular	89	2026-01-13	268	1
11682	L	Navy Blue	Adults	Regular	31	2026-03-07	268	1
11683	XL	Navy Blue	Adults	Regular	11	2026-01-22	268	1
11684	S	Charcoal Grey	Unisex	Oversized	75	2026-01-29	269	10
11685	M	Charcoal Grey	Unisex	Oversized	53	2026-01-30	269	10
11686	L	Charcoal Grey	Unisex	Oversized	36	2026-03-20	269	10
11687	XL	Charcoal Grey	Unisex	Oversized	39	2026-02-15	269	10
11688	S	White	Unisex	Oversized	67	2026-02-28	269	10
11689	M	White	Unisex	Oversized	15	2026-03-15	269	10
11690	L	White	Unisex	Oversized	91	2026-02-23	269	10
11691	XL	White	Unisex	Oversized	54	2026-01-04	269	10
11692	OS	Charcoal Grey	One Size	One Size	83	2026-03-25	270	14
11693	OS	White	One Size	One Size	59	2026-02-05	270	14
11694	S	Royal Blue	Maternity	Regular	28	2026-03-02	271	6
11695	M	Royal Blue	Maternity	Regular	27	2026-02-16	271	6
11696	L	Royal Blue	Maternity	Regular	21	2026-01-15	271	6
11697	XL	Royal Blue	Maternity	Regular	86	2026-01-20	271	6
11698	S	Charcoal Grey	Maternity	Regular	26	2026-03-28	271	6
11699	M	Charcoal Grey	Maternity	Regular	77	2026-01-31	271	6
11700	L	Charcoal Grey	Maternity	Regular	15	2026-01-09	271	6
11701	XL	Charcoal Grey	Maternity	Regular	65	2026-01-20	271	6
11702	S	White	Unisex	Oversized	51	2026-02-12	272	5
11703	M	White	Unisex	Oversized	41	2026-01-02	272	5
11704	L	White	Unisex	Oversized	59	2026-01-15	272	5
11705	XL	White	Unisex	Oversized	21	2026-03-18	272	5
11706	S	Royal Blue	Unisex	Oversized	53	2026-03-24	272	5
11707	M	Royal Blue	Unisex	Oversized	57	2026-01-26	272	5
11708	L	Royal Blue	Unisex	Oversized	21	2026-01-13	272	5
11709	XL	Royal Blue	Unisex	Oversized	82	2026-02-15	272	5
11710	XXS	Burgundy	Kids	Regular	27	2026-01-19	273	4
11711	XS	Burgundy	Kids	Regular	35	2026-03-14	273	4
11712	S	Burgundy	Kids	Regular	59	2026-02-07	273	4
11713	XXS	White	Kids	Regular	82	2026-02-07	273	4
11714	XS	White	Kids	Regular	17	2026-03-26	273	4
11715	S	White	Kids	Regular	100	2026-03-06	273	4
11716	S	Beige	Adults	Oversized	44	2026-03-25	274	12
11717	M	Beige	Adults	Oversized	70	2026-01-14	274	12
11718	L	Beige	Adults	Oversized	91	2026-03-28	274	12
11719	XL	Beige	Adults	Oversized	83	2026-02-19	274	12
11720	S	Charcoal Grey	Adults	Oversized	20	2026-03-03	274	12
11721	M	Charcoal Grey	Adults	Oversized	57	2026-01-31	274	12
11722	L	Charcoal Grey	Adults	Oversized	13	2026-03-18	274	12
11723	XL	Charcoal Grey	Adults	Oversized	91	2026-01-23	274	12
11724	S	Forest Green	Unisex	Regular	89	2026-03-28	275	12
11725	M	Forest Green	Unisex	Regular	57	2026-02-11	275	12
11726	L	Forest Green	Unisex	Regular	54	2026-03-05	275	12
11727	XL	Forest Green	Unisex	Regular	26	2026-02-06	275	12
11728	S	Black	Unisex	Regular	93	2026-01-16	275	12
11729	M	Black	Unisex	Regular	15	2026-03-04	275	12
11730	L	Black	Unisex	Regular	82	2026-01-13	275	12
11731	XL	Black	Unisex	Regular	23	2026-02-07	275	12
11732	OS	Charcoal Grey	One Size	One Size	51	2026-01-14	276	9
11733	OS	Beige	One Size	One Size	36	2026-01-10	276	9
11734	22	Forest Green	Kids	Standard Fit	19	2026-01-03	277	8
11735	23	Forest Green	Kids	Standard Fit	55	2026-01-07	277	8
11736	24	Forest Green	Kids	Standard Fit	42	2026-03-25	277	8
11737	25	Forest Green	Kids	Standard Fit	43	2026-03-05	277	8
11738	26	Forest Green	Kids	Standard Fit	53	2026-02-08	277	8
11739	22	Burgundy	Kids	Standard Fit	89	2026-02-09	277	8
11740	23	Burgundy	Kids	Standard Fit	57	2026-02-17	277	8
11741	24	Burgundy	Kids	Standard Fit	97	2026-03-08	277	8
11742	25	Burgundy	Kids	Standard Fit	85	2026-03-09	277	8
11743	26	Burgundy	Kids	Standard Fit	76	2026-03-21	277	8
11744	S	White	Unisex	Regular	69	2026-01-07	278	3
11745	M	White	Unisex	Regular	95	2026-03-25	278	3
11746	L	White	Unisex	Regular	51	2026-03-04	278	3
11747	XL	White	Unisex	Regular	95	2026-01-30	278	3
11748	S	Forest Green	Unisex	Regular	97	2026-01-17	278	3
11749	M	Forest Green	Unisex	Regular	40	2026-03-17	278	3
11750	L	Forest Green	Unisex	Regular	96	2026-02-07	278	3
11751	XL	Forest Green	Unisex	Regular	63	2026-02-24	278	3
11752	OS	White	One Size	One Size	99	2026-01-05	279	15
11753	OS	Royal Blue	One Size	One Size	60	2026-02-05	279	15
11754	S	Burgundy	Adults	Regular	88	2026-01-11	280	11
11755	M	Burgundy	Adults	Regular	70	2026-01-16	280	11
11756	L	Burgundy	Adults	Regular	10	2026-02-02	280	11
11757	XL	Burgundy	Adults	Regular	66	2026-01-24	280	11
11758	S	Beige	Adults	Regular	32	2026-02-06	280	11
11759	M	Beige	Adults	Regular	97	2026-01-17	280	11
11760	L	Beige	Adults	Regular	65	2026-02-28	280	11
11761	XL	Beige	Adults	Regular	33	2026-02-05	280	11
11762	XXS	Royal Blue	Kids	Regular	97	2026-01-12	281	12
11763	XS	Royal Blue	Kids	Regular	54	2026-01-20	281	12
11764	S	Royal Blue	Kids	Regular	14	2026-03-04	281	12
11765	XXS	White	Kids	Regular	81	2026-01-08	281	12
11766	XS	White	Kids	Regular	66	2026-01-28	281	12
11767	S	White	Kids	Regular	24	2026-01-15	281	12
11768	S	Navy Blue	Adults	Oversized	23	2026-02-11	282	12
11769	M	Navy Blue	Adults	Oversized	21	2026-03-04	282	12
11770	L	Navy Blue	Adults	Oversized	97	2026-03-07	282	12
11771	XL	Navy Blue	Adults	Oversized	56	2026-01-26	282	12
11772	S	Charcoal Grey	Adults	Oversized	10	2026-01-29	282	12
11773	M	Charcoal Grey	Adults	Oversized	80	2026-01-20	282	12
11774	L	Charcoal Grey	Adults	Oversized	99	2026-01-19	282	12
11775	XL	Charcoal Grey	Adults	Oversized	88	2026-01-11	282	12
11776	L	Beige	Plus Size	Slim	69	2026-03-01	283	1
11777	XL	Beige	Plus Size	Slim	67	2026-02-25	283	1
11778	XXL	Beige	Plus Size	Slim	52	2026-01-27	283	1
11779	L	Royal Blue	Plus Size	Slim	57	2026-01-13	283	1
11780	XL	Royal Blue	Plus Size	Slim	33	2026-01-16	283	1
11781	XXL	Royal Blue	Plus Size	Slim	93	2026-02-28	283	1
11782	L	Charcoal Grey	Plus Size	Oversized	23	2026-02-18	284	4
11783	XL	Charcoal Grey	Plus Size	Oversized	53	2026-03-04	284	4
11784	XXL	Charcoal Grey	Plus Size	Oversized	51	2026-02-13	284	4
11785	L	Navy Blue	Plus Size	Oversized	13	2026-03-07	284	4
11786	XL	Navy Blue	Plus Size	Oversized	66	2026-01-23	284	4
11787	XXL	Navy Blue	Plus Size	Oversized	39	2026-03-14	284	4
11788	L	Royal Blue	Plus Size	Oversized	70	2026-01-21	285	5
11789	XL	Royal Blue	Plus Size	Oversized	36	2026-01-04	285	5
11790	XXL	Royal Blue	Plus Size	Oversized	90	2026-03-17	285	5
11791	L	Burgundy	Plus Size	Oversized	52	2026-03-19	285	5
11792	XL	Burgundy	Plus Size	Oversized	68	2026-02-19	285	5
11793	XXL	Burgundy	Plus Size	Oversized	14	2026-03-04	285	5
11794	OS	Beige	One Size	One Size	96	2026-02-12	286	14
11795	OS	Burgundy	One Size	One Size	45	2026-03-23	286	14
11796	36	Royal Blue	Women	Standard Fit	45	2026-03-21	287	8
11797	37	Royal Blue	Women	Standard Fit	33	2026-03-16	287	8
11798	38	Royal Blue	Women	Standard Fit	66	2026-01-24	287	8
11799	39	Royal Blue	Women	Standard Fit	56	2026-02-18	287	8
11800	40	Royal Blue	Women	Standard Fit	60	2026-01-06	287	8
11801	36	Charcoal Grey	Women	Standard Fit	23	2026-03-17	287	8
11802	37	Charcoal Grey	Women	Standard Fit	99	2026-01-04	287	8
11803	38	Charcoal Grey	Women	Standard Fit	70	2026-03-01	287	8
11804	39	Charcoal Grey	Women	Standard Fit	17	2026-03-18	287	8
11805	40	Charcoal Grey	Women	Standard Fit	90	2026-02-18	287	8
11806	S	Forest Green	Unisex	Oversized	80	2026-02-26	288	4
11807	M	Forest Green	Unisex	Oversized	19	2026-01-27	288	4
11808	L	Forest Green	Unisex	Oversized	11	2026-02-05	288	4
11809	XL	Forest Green	Unisex	Oversized	72	2026-03-19	288	4
11810	S	Charcoal Grey	Unisex	Oversized	89	2026-03-23	288	4
11811	M	Charcoal Grey	Unisex	Oversized	27	2026-01-13	288	4
11812	L	Charcoal Grey	Unisex	Oversized	20	2026-02-03	288	4
11813	XL	Charcoal Grey	Unisex	Oversized	50	2026-01-28	288	4
11814	S	Black	Adults	Regular	96	2026-01-31	289	6
11815	M	Black	Adults	Regular	17	2026-03-17	289	6
11816	L	Black	Adults	Regular	34	2026-02-21	289	6
11817	XL	Black	Adults	Regular	25	2026-01-22	289	6
11818	S	Navy Blue	Adults	Regular	87	2026-03-04	289	6
11819	M	Navy Blue	Adults	Regular	19	2026-03-18	289	6
11820	L	Navy Blue	Adults	Regular	93	2026-02-22	289	6
11821	XL	Navy Blue	Adults	Regular	68	2026-01-10	289	6
11822	S	Charcoal Grey	Adults	Slim	88	2026-02-03	290	4
11823	M	Charcoal Grey	Adults	Slim	75	2026-02-28	290	4
11824	L	Charcoal Grey	Adults	Slim	77	2026-03-14	290	4
11825	XL	Charcoal Grey	Adults	Slim	71	2026-01-17	290	4
11826	S	Burgundy	Adults	Slim	83	2026-03-09	290	4
11827	M	Burgundy	Adults	Slim	36	2026-03-04	290	4
11828	L	Burgundy	Adults	Slim	93	2026-03-04	290	4
11829	XL	Burgundy	Adults	Slim	56	2026-01-05	290	4
11830	S	Beige	Adults	Regular	91	2026-01-23	291	5
11831	M	Beige	Adults	Regular	83	2026-03-11	291	5
11832	L	Beige	Adults	Regular	22	2026-02-28	291	5
11833	XL	Beige	Adults	Regular	36	2026-01-26	291	5
11834	S	Navy Blue	Adults	Regular	78	2026-02-12	291	5
11835	M	Navy Blue	Adults	Regular	11	2026-01-14	291	5
11836	L	Navy Blue	Adults	Regular	18	2026-01-22	291	5
11837	XL	Navy Blue	Adults	Regular	62	2026-02-03	291	5
11838	S	Black	Adults	Regular	67	2026-03-17	292	12
11839	M	Black	Adults	Regular	38	2026-03-16	292	12
11840	L	Black	Adults	Regular	84	2026-02-24	292	12
11841	XL	Black	Adults	Regular	46	2026-03-23	292	12
11842	S	Burgundy	Adults	Regular	36	2026-02-26	292	12
11843	M	Burgundy	Adults	Regular	22	2026-02-20	292	12
11844	L	Burgundy	Adults	Regular	34	2026-01-30	292	12
11845	XL	Burgundy	Adults	Regular	72	2026-03-05	292	12
11846	OS	Beige	One Size	One Size	54	2026-03-15	293	9
11847	OS	Burgundy	One Size	One Size	27	2026-03-12	293	9
11848	L	Navy Blue	Plus Size	Regular	84	2026-03-06	294	2
11849	XL	Navy Blue	Plus Size	Regular	33	2026-02-21	294	2
11850	XXL	Navy Blue	Plus Size	Regular	51	2026-01-18	294	2
11851	L	Forest Green	Plus Size	Regular	79	2026-03-02	294	2
11852	XL	Forest Green	Plus Size	Regular	84	2026-01-24	294	2
11853	XXL	Forest Green	Plus Size	Regular	70	2026-01-04	294	2
11854	OS	Charcoal Grey	One Size	One Size	36	2026-02-22	295	14
11855	OS	Burgundy	One Size	One Size	84	2026-01-19	295	14
11856	S	Black	Maternity	Regular	64	2026-03-14	296	1
11857	M	Black	Maternity	Regular	47	2026-02-04	296	1
11858	L	Black	Maternity	Regular	51	2026-01-15	296	1
11859	XL	Black	Maternity	Regular	99	2026-02-14	296	1
11860	S	Beige	Maternity	Regular	84	2026-02-14	296	1
11861	M	Beige	Maternity	Regular	14	2026-03-26	296	1
11862	L	Beige	Maternity	Regular	46	2026-03-06	296	1
11863	XL	Beige	Maternity	Regular	42	2026-01-10	296	1
11864	S	Black	Adults	Slim	44	2026-03-10	297	4
11865	M	Black	Adults	Slim	35	2026-02-21	297	4
11866	L	Black	Adults	Slim	33	2026-03-26	297	4
11867	XL	Black	Adults	Slim	10	2026-03-25	297	4
11868	S	White	Adults	Slim	13	2026-01-27	297	4
11869	M	White	Adults	Slim	91	2026-02-25	297	4
11870	L	White	Adults	Slim	53	2026-03-06	297	4
11871	XL	White	Adults	Slim	93	2026-01-07	297	4
11872	40	Royal Blue	Men	Wide Fit	43	2026-01-27	298	8
11873	41	Royal Blue	Men	Wide Fit	71	2026-02-05	298	8
11874	42	Royal Blue	Men	Wide Fit	66	2026-01-13	298	8
11875	43	Royal Blue	Men	Wide Fit	70	2026-01-21	298	8
11876	44	Royal Blue	Men	Wide Fit	69	2026-03-25	298	8
11877	40	Beige	Men	Wide Fit	32	2026-02-24	298	8
11878	41	Beige	Men	Wide Fit	82	2026-03-07	298	8
11879	42	Beige	Men	Wide Fit	48	2026-02-27	298	8
11880	43	Beige	Men	Wide Fit	44	2026-03-22	298	8
11881	44	Beige	Men	Wide Fit	53	2026-02-09	298	8
11882	OS	White	One Size	One Size	96	2026-02-08	299	9
11883	OS	Forest Green	One Size	One Size	83	2026-03-16	299	9
11884	S	Burgundy	Maternity	Regular	99	2026-01-18	300	4
11885	M	Burgundy	Maternity	Regular	49	2026-01-04	300	4
11886	L	Burgundy	Maternity	Regular	82	2026-01-30	300	4
11887	XL	Burgundy	Maternity	Regular	100	2026-03-25	300	4
11888	S	Beige	Maternity	Regular	59	2026-01-11	300	4
11889	M	Beige	Maternity	Regular	73	2026-01-30	300	4
11890	L	Beige	Maternity	Regular	56	2026-03-23	300	4
11891	XL	Beige	Maternity	Regular	11	2026-03-13	300	4
11892	S	Burgundy	Unisex	Regular	57	2026-03-10	301	12
11893	M	Burgundy	Unisex	Regular	80	2026-01-06	301	12
11894	L	Burgundy	Unisex	Regular	78	2026-02-20	301	12
11895	XL	Burgundy	Unisex	Regular	21	2026-02-26	301	12
11896	S	Black	Unisex	Regular	15	2026-03-28	301	12
11897	M	Black	Unisex	Regular	41	2026-01-15	301	12
11898	L	Black	Unisex	Regular	22	2026-01-17	301	12
11899	XL	Black	Unisex	Regular	68	2026-03-20	301	12
11900	S	Forest Green	Maternity	Regular	73	2026-01-10	302	6
11901	M	Forest Green	Maternity	Regular	25	2026-01-13	302	6
11902	L	Forest Green	Maternity	Regular	99	2026-03-19	302	6
11903	XL	Forest Green	Maternity	Regular	15	2026-02-26	302	6
11904	S	Beige	Maternity	Regular	40	2026-02-08	302	6
11905	M	Beige	Maternity	Regular	42	2026-03-01	302	6
11906	L	Beige	Maternity	Regular	29	2026-02-11	302	6
11907	XL	Beige	Maternity	Regular	65	2026-03-10	302	6
11908	XXS	Navy Blue	Kids	Oversized	16	2026-02-16	303	4
11909	XS	Navy Blue	Kids	Oversized	93	2026-02-22	303	4
11910	S	Navy Blue	Kids	Oversized	33	2026-03-14	303	4
11911	XXS	Black	Kids	Oversized	23	2026-02-15	303	4
11912	XS	Black	Kids	Oversized	82	2026-01-08	303	4
11913	S	Black	Kids	Oversized	50	2026-03-22	303	4
11914	OS	Royal Blue	One Size	One Size	38	2026-02-17	304	9
11915	OS	Black	One Size	One Size	84	2026-03-05	304	9
11916	S	Charcoal Grey	Unisex	Oversized	62	2026-03-22	305	6
11917	M	Charcoal Grey	Unisex	Oversized	44	2026-01-12	305	6
11918	L	Charcoal Grey	Unisex	Oversized	98	2026-02-04	305	6
11919	XL	Charcoal Grey	Unisex	Oversized	70	2026-01-25	305	6
11920	S	Navy Blue	Unisex	Oversized	87	2026-01-03	305	6
11921	M	Navy Blue	Unisex	Oversized	10	2026-02-04	305	6
11922	L	Navy Blue	Unisex	Oversized	81	2026-03-05	305	6
11923	XL	Navy Blue	Unisex	Oversized	36	2026-01-19	305	6
11924	XXS	Forest Green	Kids	Slim	90	2026-01-21	306	1
11925	XS	Forest Green	Kids	Slim	81	2026-02-24	306	1
11926	S	Forest Green	Kids	Slim	38	2026-03-28	306	1
11927	XXS	Royal Blue	Kids	Slim	38	2026-01-16	306	1
11928	XS	Royal Blue	Kids	Slim	100	2026-02-26	306	1
11929	S	Royal Blue	Kids	Slim	54	2026-03-20	306	1
11930	L	Charcoal Grey	Plus Size	Regular	76	2026-01-24	307	9
11931	XL	Charcoal Grey	Plus Size	Regular	82	2026-03-22	307	9
11932	XXL	Charcoal Grey	Plus Size	Regular	43	2026-03-06	307	9
11933	L	Forest Green	Plus Size	Regular	99	2026-03-13	307	9
11934	XL	Forest Green	Plus Size	Regular	84	2026-01-01	307	9
11935	XXL	Forest Green	Plus Size	Regular	23	2026-01-07	307	9
11936	XXS	Charcoal Grey	Kids	Regular	72	2026-01-08	308	4
11937	XS	Charcoal Grey	Kids	Regular	16	2026-02-14	308	4
11938	S	Charcoal Grey	Kids	Regular	45	2026-03-18	308	4
11939	XXS	Beige	Kids	Regular	11	2026-03-22	308	4
11940	XS	Beige	Kids	Regular	37	2026-02-27	308	4
11941	S	Beige	Kids	Regular	75	2026-02-25	308	4
11942	S	Navy Blue	Adults	Slim	54	2026-01-08	309	4
11943	M	Navy Blue	Adults	Slim	44	2026-01-09	309	4
11944	L	Navy Blue	Adults	Slim	80	2026-03-16	309	4
11945	XL	Navy Blue	Adults	Slim	73	2026-03-19	309	4
11946	S	Charcoal Grey	Adults	Slim	76	2026-01-19	309	4
11947	M	Charcoal Grey	Adults	Slim	81	2026-03-28	309	4
11948	L	Charcoal Grey	Adults	Slim	32	2026-03-08	309	4
11949	XL	Charcoal Grey	Adults	Slim	49	2026-03-07	309	4
11950	S	Royal Blue	Maternity	Regular	35	2026-03-14	310	3
11951	M	Royal Blue	Maternity	Regular	83	2026-02-10	310	3
11952	L	Royal Blue	Maternity	Regular	87	2026-02-15	310	3
11953	XL	Royal Blue	Maternity	Regular	70	2026-01-14	310	3
11954	S	Forest Green	Maternity	Regular	90	2026-03-22	310	3
11955	M	Forest Green	Maternity	Regular	77	2026-01-28	310	3
11956	L	Forest Green	Maternity	Regular	57	2026-03-08	310	3
11957	XL	Forest Green	Maternity	Regular	74	2026-02-17	310	3
11958	XXS	Beige	Kids	Regular	93	2026-01-09	311	12
11959	XS	Beige	Kids	Regular	89	2026-03-13	311	12
11960	S	Beige	Kids	Regular	43	2026-03-15	311	12
11961	XXS	Burgundy	Kids	Regular	24	2026-03-07	311	12
11962	XS	Burgundy	Kids	Regular	77	2026-03-24	311	12
11963	S	Burgundy	Kids	Regular	83	2026-01-05	311	12
11964	S	Beige	Maternity	Oversized	17	2026-03-11	312	10
11965	M	Beige	Maternity	Oversized	59	2026-01-22	312	10
11966	L	Beige	Maternity	Oversized	21	2026-02-28	312	10
11967	XL	Beige	Maternity	Oversized	92	2026-02-13	312	10
11968	S	Forest Green	Maternity	Oversized	41	2026-03-01	312	10
11969	M	Forest Green	Maternity	Oversized	100	2026-03-21	312	10
11970	L	Forest Green	Maternity	Oversized	63	2026-03-10	312	10
11971	XL	Forest Green	Maternity	Oversized	16	2026-01-18	312	10
11972	16	White	Infants	Standard Fit	63	2026-02-04	313	8
11973	17	White	Infants	Standard Fit	68	2026-02-08	313	8
11974	18	White	Infants	Standard Fit	70	2026-01-08	313	8
11975	19	White	Infants	Standard Fit	75	2026-02-19	313	8
11976	20	White	Infants	Standard Fit	43	2026-03-24	313	8
11977	16	Navy Blue	Infants	Standard Fit	53	2026-01-28	313	8
11978	17	Navy Blue	Infants	Standard Fit	26	2026-01-24	313	8
11979	18	Navy Blue	Infants	Standard Fit	23	2026-01-19	313	8
11980	19	Navy Blue	Infants	Standard Fit	16	2026-02-20	313	8
11981	20	Navy Blue	Infants	Standard Fit	91	2026-03-18	313	8
11982	S	Charcoal Grey	Maternity	Oversized	51	2026-03-03	314	6
11983	M	Charcoal Grey	Maternity	Oversized	100	2026-01-10	314	6
11984	L	Charcoal Grey	Maternity	Oversized	95	2026-02-23	314	6
11985	XL	Charcoal Grey	Maternity	Oversized	59	2026-01-22	314	6
11986	S	White	Maternity	Oversized	23	2026-02-22	314	6
11987	M	White	Maternity	Oversized	34	2026-03-23	314	6
11988	L	White	Maternity	Oversized	88	2026-02-16	314	6
11989	XL	White	Maternity	Oversized	99	2026-03-16	314	6
11990	S	Burgundy	Unisex	Slim	30	2026-02-23	315	11
11991	M	Burgundy	Unisex	Slim	27	2026-01-11	315	11
11992	L	Burgundy	Unisex	Slim	85	2026-02-26	315	11
11993	XL	Burgundy	Unisex	Slim	11	2026-03-26	315	11
11994	S	Beige	Unisex	Slim	92	2026-03-23	315	11
11995	M	Beige	Unisex	Slim	14	2026-01-04	315	11
11996	L	Beige	Unisex	Slim	39	2026-03-25	315	11
11997	XL	Beige	Unisex	Slim	35	2026-01-11	315	11
11998	S	Royal Blue	Adults	Oversized	15	2026-03-15	316	9
11999	M	Royal Blue	Adults	Oversized	90	2026-03-23	316	9
12000	L	Royal Blue	Adults	Oversized	36	2026-02-27	316	9
12001	XL	Royal Blue	Adults	Oversized	21	2026-01-30	316	9
12002	S	Charcoal Grey	Adults	Oversized	39	2026-01-09	316	9
12003	M	Charcoal Grey	Adults	Oversized	30	2026-01-01	316	9
12004	L	Charcoal Grey	Adults	Oversized	43	2026-02-07	316	9
12005	XL	Charcoal Grey	Adults	Oversized	99	2026-01-15	316	9
12006	L	Navy Blue	Plus Size	Regular	85	2026-01-21	317	10
12007	XL	Navy Blue	Plus Size	Regular	14	2026-03-06	317	10
12008	XXL	Navy Blue	Plus Size	Regular	84	2026-03-18	317	10
12009	L	Charcoal Grey	Plus Size	Regular	38	2026-02-11	317	10
12010	XL	Charcoal Grey	Plus Size	Regular	70	2026-01-17	317	10
12011	XXL	Charcoal Grey	Plus Size	Regular	28	2026-01-28	317	10
12012	OS	Navy Blue	One Size	One Size	96	2026-03-27	318	9
12013	OS	Burgundy	One Size	One Size	20	2026-03-25	318	9
12014	XXS	Black	Kids	Oversized	55	2026-01-31	319	5
12015	XS	Black	Kids	Oversized	90	2026-01-02	319	5
12016	S	Black	Kids	Oversized	76	2026-01-21	319	5
12017	XXS	Beige	Kids	Oversized	62	2026-03-12	319	5
12018	XS	Beige	Kids	Oversized	97	2026-01-23	319	5
12019	S	Beige	Kids	Oversized	16	2026-02-12	319	5
12020	OS	Navy Blue	One Size	One Size	56	2026-03-01	320	14
12021	OS	Forest Green	One Size	One Size	13	2026-02-03	320	14
12022	XXS	Black	Kids	Oversized	80	2026-01-30	321	10
12023	XS	Black	Kids	Oversized	78	2026-02-27	321	10
12024	S	Black	Kids	Oversized	35	2026-02-03	321	10
12025	XXS	Forest Green	Kids	Oversized	46	2026-03-16	321	10
12026	XS	Forest Green	Kids	Oversized	64	2026-03-02	321	10
12027	S	Forest Green	Kids	Oversized	40	2026-02-11	321	10
12028	S	White	Unisex	Oversized	49	2026-02-03	322	6
12029	M	White	Unisex	Oversized	89	2026-02-17	322	6
12030	L	White	Unisex	Oversized	42	2026-01-21	322	6
12031	XL	White	Unisex	Oversized	20	2026-02-15	322	6
12032	S	Beige	Unisex	Oversized	40	2026-01-01	322	6
12033	M	Beige	Unisex	Oversized	10	2026-02-04	322	6
12034	L	Beige	Unisex	Oversized	51	2026-02-19	322	6
12035	XL	Beige	Unisex	Oversized	34	2026-01-09	322	6
12036	XXS	White	Kids	Slim	30	2026-03-28	323	11
12037	XS	White	Kids	Slim	44	2026-02-18	323	11
12038	S	White	Kids	Slim	24	2026-03-08	323	11
12039	XXS	Black	Kids	Slim	52	2026-02-05	323	11
12040	XS	Black	Kids	Slim	70	2026-01-28	323	11
12041	S	Black	Kids	Slim	97	2026-03-08	323	11
12042	XXS	Beige	Kids	Oversized	42	2026-02-28	324	2
12043	XS	Beige	Kids	Oversized	96	2026-01-18	324	2
12044	S	Beige	Kids	Oversized	16	2026-01-16	324	2
12045	XXS	Navy Blue	Kids	Oversized	60	2026-02-10	324	2
12046	XS	Navy Blue	Kids	Oversized	51	2026-03-22	324	2
12047	S	Navy Blue	Kids	Oversized	34	2026-01-30	324	2
12048	S	Beige	Unisex	Oversized	23	2026-02-04	325	4
12049	M	Beige	Unisex	Oversized	25	2026-02-08	325	4
12050	L	Beige	Unisex	Oversized	93	2026-01-08	325	4
12051	XL	Beige	Unisex	Oversized	19	2026-03-06	325	4
12052	S	Burgundy	Unisex	Oversized	62	2026-02-26	325	4
12053	M	Burgundy	Unisex	Oversized	29	2026-02-26	325	4
12054	L	Burgundy	Unisex	Oversized	74	2026-02-25	325	4
12055	XL	Burgundy	Unisex	Oversized	57	2026-01-12	325	4
12056	S	Beige	Adults	Regular	51	2026-02-28	326	7
12057	M	Beige	Adults	Regular	63	2026-02-15	326	7
12058	L	Beige	Adults	Regular	35	2026-01-23	326	7
12059	XL	Beige	Adults	Regular	50	2026-02-05	326	7
12060	S	White	Adults	Regular	100	2026-03-24	326	7
12061	M	White	Adults	Regular	55	2026-03-25	326	7
12062	L	White	Adults	Regular	39	2026-02-10	326	7
12063	XL	White	Adults	Regular	68	2026-01-15	326	7
12064	S	White	Adults	Oversized	71	2026-01-13	327	4
12065	M	White	Adults	Oversized	89	2026-03-04	327	4
12066	L	White	Adults	Oversized	87	2026-01-02	327	4
12067	XL	White	Adults	Oversized	97	2026-02-23	327	4
12068	S	Black	Adults	Oversized	27	2026-01-03	327	4
12069	M	Black	Adults	Oversized	47	2026-01-07	327	4
12070	L	Black	Adults	Oversized	50	2026-03-03	327	4
12071	XL	Black	Adults	Oversized	87	2026-01-19	327	4
12072	S	White	Adults	Oversized	13	2026-02-18	328	7
12073	M	White	Adults	Oversized	76	2026-02-15	328	7
12074	L	White	Adults	Oversized	48	2026-02-02	328	7
12075	XL	White	Adults	Oversized	71	2026-03-15	328	7
12076	S	Royal Blue	Adults	Oversized	90	2026-01-22	328	7
12077	M	Royal Blue	Adults	Oversized	39	2026-02-14	328	7
12078	L	Royal Blue	Adults	Oversized	38	2026-03-16	328	7
12079	XL	Royal Blue	Adults	Oversized	16	2026-01-12	328	7
12080	S	Royal Blue	Maternity	Regular	95	2026-03-13	329	12
12081	M	Royal Blue	Maternity	Regular	60	2026-01-14	329	12
12082	L	Royal Blue	Maternity	Regular	19	2026-01-04	329	12
12083	XL	Royal Blue	Maternity	Regular	32	2026-02-21	329	12
12084	S	Navy Blue	Maternity	Regular	97	2026-01-23	329	12
12085	M	Navy Blue	Maternity	Regular	37	2026-02-11	329	12
12086	L	Navy Blue	Maternity	Regular	57	2026-02-28	329	12
12087	XL	Navy Blue	Maternity	Regular	89	2026-02-04	329	12
12088	XXS	White	Kids	Oversized	48	2026-02-24	330	12
12089	XS	White	Kids	Oversized	19	2026-01-12	330	12
12090	S	White	Kids	Oversized	46	2026-03-16	330	12
12091	XXS	Forest Green	Kids	Oversized	95	2026-03-24	330	12
12092	XS	Forest Green	Kids	Oversized	28	2026-01-19	330	12
12093	S	Forest Green	Kids	Oversized	17	2026-03-23	330	12
12094	S	Burgundy	Unisex	Oversized	55	2026-02-19	331	12
12095	M	Burgundy	Unisex	Oversized	63	2026-02-28	331	12
12096	L	Burgundy	Unisex	Oversized	79	2026-01-22	331	12
12097	XL	Burgundy	Unisex	Oversized	83	2026-02-16	331	12
12098	S	White	Unisex	Oversized	38	2026-02-20	331	12
12099	M	White	Unisex	Oversized	79	2026-01-23	331	12
12100	L	White	Unisex	Oversized	57	2026-03-15	331	12
12101	XL	White	Unisex	Oversized	29	2026-01-20	331	12
12102	S	Charcoal Grey	Adults	Regular	85	2026-01-05	332	2
12103	M	Charcoal Grey	Adults	Regular	100	2026-03-20	332	2
12104	L	Charcoal Grey	Adults	Regular	68	2026-03-06	332	2
12105	XL	Charcoal Grey	Adults	Regular	45	2026-02-14	332	2
12106	S	White	Adults	Regular	74	2026-03-27	332	2
12107	M	White	Adults	Regular	47	2026-01-20	332	2
12108	L	White	Adults	Regular	79	2026-03-24	332	2
12109	XL	White	Adults	Regular	43	2026-03-27	332	2
12110	22	Navy Blue	Kids	Standard Fit	93	2026-03-06	333	8
12111	23	Navy Blue	Kids	Standard Fit	62	2026-01-25	333	8
12112	24	Navy Blue	Kids	Standard Fit	62	2026-01-28	333	8
12113	25	Navy Blue	Kids	Standard Fit	65	2026-03-21	333	8
12114	26	Navy Blue	Kids	Standard Fit	10	2026-01-28	333	8
12115	22	Burgundy	Kids	Standard Fit	76	2026-03-05	333	8
12116	23	Burgundy	Kids	Standard Fit	53	2026-03-09	333	8
12117	24	Burgundy	Kids	Standard Fit	21	2026-01-28	333	8
12118	25	Burgundy	Kids	Standard Fit	80	2026-01-25	333	8
12119	26	Burgundy	Kids	Standard Fit	47	2026-01-06	333	8
12120	L	Black	Plus Size	Regular	91	2026-03-14	334	7
12121	XL	Black	Plus Size	Regular	58	2026-02-25	334	7
12122	XXL	Black	Plus Size	Regular	67	2026-02-06	334	7
12123	L	Forest Green	Plus Size	Regular	31	2026-02-25	334	7
12124	XL	Forest Green	Plus Size	Regular	67	2026-01-18	334	7
12125	XXL	Forest Green	Plus Size	Regular	55	2026-02-12	334	7
12126	S	Forest Green	Maternity	Slim	44	2026-01-23	335	3
12127	M	Forest Green	Maternity	Slim	89	2026-01-06	335	3
12128	L	Forest Green	Maternity	Slim	55	2026-02-16	335	3
12129	XL	Forest Green	Maternity	Slim	62	2026-02-18	335	3
12130	S	Navy Blue	Maternity	Slim	16	2026-03-07	335	3
12131	M	Navy Blue	Maternity	Slim	92	2026-02-28	335	3
12132	L	Navy Blue	Maternity	Slim	26	2026-01-05	335	3
12133	XL	Navy Blue	Maternity	Slim	96	2026-03-15	335	3
12134	S	White	Unisex	Regular	33	2026-01-11	336	12
12135	M	White	Unisex	Regular	72	2026-01-26	336	12
12136	L	White	Unisex	Regular	100	2026-03-02	336	12
12137	XL	White	Unisex	Regular	93	2026-01-30	336	12
12138	S	Burgundy	Unisex	Regular	75	2026-01-31	336	12
12139	M	Burgundy	Unisex	Regular	74	2026-02-10	336	12
12140	L	Burgundy	Unisex	Regular	28	2026-02-20	336	12
12141	XL	Burgundy	Unisex	Regular	59	2026-01-13	336	12
12142	S	Burgundy	Unisex	Oversized	13	2026-03-24	337	5
12143	M	Burgundy	Unisex	Oversized	75	2026-03-27	337	5
12144	L	Burgundy	Unisex	Oversized	29	2026-03-24	337	5
12145	XL	Burgundy	Unisex	Oversized	72	2026-03-10	337	5
12146	S	White	Unisex	Oversized	17	2026-03-10	337	5
12147	M	White	Unisex	Oversized	47	2026-01-19	337	5
12148	L	White	Unisex	Oversized	72	2026-02-05	337	5
12149	XL	White	Unisex	Oversized	31	2026-01-04	337	5
12150	16	Navy Blue	Infants	Standard Fit	29	2026-01-06	338	8
12151	17	Navy Blue	Infants	Standard Fit	90	2026-01-09	338	8
12152	18	Navy Blue	Infants	Standard Fit	49	2026-01-03	338	8
12153	19	Navy Blue	Infants	Standard Fit	78	2026-03-25	338	8
12154	20	Navy Blue	Infants	Standard Fit	52	2026-01-28	338	8
12155	16	Beige	Infants	Standard Fit	76	2026-02-07	338	8
12156	17	Beige	Infants	Standard Fit	34	2026-01-31	338	8
12157	18	Beige	Infants	Standard Fit	11	2026-01-02	338	8
12158	19	Beige	Infants	Standard Fit	12	2026-01-12	338	8
12159	20	Beige	Infants	Standard Fit	66	2026-03-16	338	8
12160	S	Burgundy	Unisex	Oversized	31	2026-01-27	339	2
12161	M	Burgundy	Unisex	Oversized	87	2026-02-11	339	2
12162	L	Burgundy	Unisex	Oversized	34	2026-02-25	339	2
12163	XL	Burgundy	Unisex	Oversized	36	2026-01-29	339	2
12164	S	Charcoal Grey	Unisex	Oversized	81	2026-02-04	339	2
12165	M	Charcoal Grey	Unisex	Oversized	66	2026-01-06	339	2
12166	L	Charcoal Grey	Unisex	Oversized	79	2026-03-13	339	2
12167	XL	Charcoal Grey	Unisex	Oversized	100	2026-03-06	339	2
12168	S	Beige	Unisex	Slim	25	2026-03-03	340	12
12169	M	Beige	Unisex	Slim	92	2026-02-11	340	12
12170	L	Beige	Unisex	Slim	78	2026-01-19	340	12
12171	XL	Beige	Unisex	Slim	88	2026-02-26	340	12
12172	S	White	Unisex	Slim	15	2026-03-15	340	12
12173	M	White	Unisex	Slim	76	2026-03-26	340	12
12174	L	White	Unisex	Slim	22	2026-01-31	340	12
12175	XL	White	Unisex	Slim	28	2026-02-12	340	12
12176	XXS	Black	Kids	Slim	33	2026-03-01	341	2
12177	XS	Black	Kids	Slim	11	2026-03-05	341	2
12178	S	Black	Kids	Slim	34	2026-02-18	341	2
12179	XXS	Beige	Kids	Slim	62	2026-02-05	341	2
12180	XS	Beige	Kids	Slim	37	2026-03-25	341	2
12181	S	Beige	Kids	Slim	78	2026-03-03	341	2
12182	XXS	Black	Kids	Slim	12	2026-03-11	342	7
12183	XS	Black	Kids	Slim	46	2026-01-22	342	7
12184	S	Black	Kids	Slim	41	2026-01-28	342	7
12185	XXS	Royal Blue	Kids	Slim	29	2026-01-31	342	7
12186	XS	Royal Blue	Kids	Slim	23	2026-03-04	342	7
12187	S	Royal Blue	Kids	Slim	14	2026-03-23	342	7
12188	XXS	Black	Kids	Regular	64	2026-01-29	343	2
12189	XS	Black	Kids	Regular	75	2026-01-16	343	2
12190	S	Black	Kids	Regular	61	2026-02-19	343	2
12191	XXS	Charcoal Grey	Kids	Regular	52	2026-03-22	343	2
12192	XS	Charcoal Grey	Kids	Regular	74	2026-01-10	343	2
12193	S	Charcoal Grey	Kids	Regular	47	2026-02-24	343	2
12194	OS	White	One Size	One Size	90	2026-02-09	344	15
12195	OS	Charcoal Grey	One Size	One Size	26	2026-01-04	344	15
12196	S	Royal Blue	Adults	Slim	17	2026-02-25	345	6
12197	M	Royal Blue	Adults	Slim	72	2026-02-10	345	6
12198	L	Royal Blue	Adults	Slim	62	2026-02-15	345	6
12199	XL	Royal Blue	Adults	Slim	94	2026-02-26	345	6
12200	S	Beige	Adults	Slim	58	2026-02-21	345	6
12201	M	Beige	Adults	Slim	92	2026-02-04	345	6
12202	L	Beige	Adults	Slim	87	2026-03-02	345	6
12203	XL	Beige	Adults	Slim	13	2026-03-07	345	6
12204	L	Forest Green	Plus Size	Slim	23	2026-03-06	346	13
12205	XL	Forest Green	Plus Size	Slim	86	2026-03-27	346	13
12206	XXL	Forest Green	Plus Size	Slim	54	2026-02-15	346	13
12207	L	Burgundy	Plus Size	Slim	72	2026-02-05	346	13
12208	XL	Burgundy	Plus Size	Slim	34	2026-02-05	346	13
12209	XXL	Burgundy	Plus Size	Slim	28	2026-02-01	346	13
12210	S	Charcoal Grey	Adults	Slim	40	2026-01-25	347	6
12211	M	Charcoal Grey	Adults	Slim	98	2026-02-21	347	6
12212	L	Charcoal Grey	Adults	Slim	23	2026-02-17	347	6
12213	XL	Charcoal Grey	Adults	Slim	57	2026-03-24	347	6
12214	S	Navy Blue	Adults	Slim	49	2026-02-12	347	6
12215	M	Navy Blue	Adults	Slim	48	2026-03-19	347	6
12216	L	Navy Blue	Adults	Slim	97	2026-02-10	347	6
12217	XL	Navy Blue	Adults	Slim	95	2026-03-22	347	6
12218	OS	Beige	One Size	One Size	54	2026-03-10	348	9
12219	OS	Royal Blue	One Size	One Size	57	2026-03-27	348	9
12220	XXS	Navy Blue	Kids	Slim	56	2026-03-03	349	4
12221	XS	Navy Blue	Kids	Slim	38	2026-02-15	349	4
12222	S	Navy Blue	Kids	Slim	31	2026-01-26	349	4
12223	XXS	Black	Kids	Slim	59	2026-01-27	349	4
12224	XS	Black	Kids	Slim	58	2026-01-26	349	4
12225	S	Black	Kids	Slim	47	2026-01-15	349	4
12226	S	Beige	Unisex	Oversized	82	2026-02-06	350	13
12227	M	Beige	Unisex	Oversized	11	2026-02-01	350	13
12228	L	Beige	Unisex	Oversized	71	2026-01-14	350	13
12229	XL	Beige	Unisex	Oversized	50	2026-01-05	350	13
12230	S	Black	Unisex	Oversized	13	2026-03-04	350	13
12231	M	Black	Unisex	Oversized	76	2026-01-29	350	13
12232	L	Black	Unisex	Oversized	89	2026-03-05	350	13
12233	XL	Black	Unisex	Oversized	50	2026-02-21	350	13
12234	S	Burgundy	Maternity	Oversized	83	2026-01-09	351	2
12235	M	Burgundy	Maternity	Oversized	29	2026-03-08	351	2
12236	L	Burgundy	Maternity	Oversized	43	2026-01-16	351	2
12237	XL	Burgundy	Maternity	Oversized	13	2026-03-14	351	2
12238	S	Forest Green	Maternity	Oversized	87	2026-03-10	351	2
12239	M	Forest Green	Maternity	Oversized	35	2026-03-12	351	2
12240	L	Forest Green	Maternity	Oversized	93	2026-02-04	351	2
12241	XL	Forest Green	Maternity	Oversized	92	2026-02-25	351	2
12242	36	Burgundy	Women	Wide Fit	79	2026-02-28	352	8
12243	37	Burgundy	Women	Wide Fit	28	2026-03-25	352	8
12244	38	Burgundy	Women	Wide Fit	23	2026-01-29	352	8
12245	39	Burgundy	Women	Wide Fit	38	2026-03-05	352	8
12246	40	Burgundy	Women	Wide Fit	42	2026-03-23	352	8
12247	36	Royal Blue	Women	Wide Fit	100	2026-01-18	352	8
12248	37	Royal Blue	Women	Wide Fit	20	2026-02-17	352	8
12249	38	Royal Blue	Women	Wide Fit	80	2026-01-08	352	8
12250	39	Royal Blue	Women	Wide Fit	67	2026-01-18	352	8
12251	40	Royal Blue	Women	Wide Fit	66	2026-02-01	352	8
12252	S	Forest Green	Maternity	Oversized	44	2026-02-14	353	12
12253	M	Forest Green	Maternity	Oversized	44	2026-02-05	353	12
12254	L	Forest Green	Maternity	Oversized	68	2026-02-25	353	12
12255	XL	Forest Green	Maternity	Oversized	55	2026-01-24	353	12
12256	S	Navy Blue	Maternity	Oversized	79	2026-02-18	353	12
12257	M	Navy Blue	Maternity	Oversized	86	2026-02-07	353	12
12258	L	Navy Blue	Maternity	Oversized	74	2026-03-17	353	12
12259	XL	Navy Blue	Maternity	Oversized	79	2026-03-19	353	12
12260	S	Burgundy	Adults	Regular	27	2026-03-09	354	11
12261	M	Burgundy	Adults	Regular	49	2026-02-21	354	11
12262	L	Burgundy	Adults	Regular	34	2026-01-07	354	11
12263	XL	Burgundy	Adults	Regular	53	2026-02-18	354	11
12264	S	Forest Green	Adults	Regular	69	2026-02-16	354	11
12265	M	Forest Green	Adults	Regular	23	2026-02-18	354	11
12266	L	Forest Green	Adults	Regular	52	2026-01-07	354	11
12267	XL	Forest Green	Adults	Regular	46	2026-01-30	354	11
12268	S	Forest Green	Adults	Regular	27	2026-01-16	355	10
12269	M	Forest Green	Adults	Regular	81	2026-01-31	355	10
12270	L	Forest Green	Adults	Regular	93	2026-03-23	355	10
12271	XL	Forest Green	Adults	Regular	88	2026-02-27	355	10
12272	S	Black	Adults	Regular	27	2026-02-17	355	10
12273	M	Black	Adults	Regular	23	2026-03-18	355	10
12274	L	Black	Adults	Regular	61	2026-01-13	355	10
12275	XL	Black	Adults	Regular	84	2026-01-13	355	10
12276	S	White	Unisex	Slim	48	2026-02-19	356	3
12277	M	White	Unisex	Slim	89	2026-01-10	356	3
12278	L	White	Unisex	Slim	76	2026-03-24	356	3
12279	XL	White	Unisex	Slim	50	2026-02-07	356	3
12280	S	Royal Blue	Unisex	Slim	54	2026-03-19	356	3
12281	M	Royal Blue	Unisex	Slim	40	2026-03-10	356	3
12282	L	Royal Blue	Unisex	Slim	50	2026-03-08	356	3
12283	XL	Royal Blue	Unisex	Slim	96	2026-02-18	356	3
12284	40	Royal Blue	Men	Wide Fit	31	2026-02-16	357	8
12285	41	Royal Blue	Men	Wide Fit	37	2026-03-23	357	8
12286	42	Royal Blue	Men	Wide Fit	25	2026-02-24	357	8
12287	43	Royal Blue	Men	Wide Fit	95	2026-02-07	357	8
12288	44	Royal Blue	Men	Wide Fit	11	2026-03-01	357	8
12289	40	White	Men	Wide Fit	65	2026-01-22	357	8
12290	41	White	Men	Wide Fit	80	2026-03-23	357	8
12291	42	White	Men	Wide Fit	18	2026-02-12	357	8
12292	43	White	Men	Wide Fit	36	2026-03-17	357	8
12293	44	White	Men	Wide Fit	31	2026-02-26	357	8
12294	XXS	Charcoal Grey	Kids	Oversized	71	2026-01-23	358	6
12295	XS	Charcoal Grey	Kids	Oversized	16	2026-03-10	358	6
12296	S	Charcoal Grey	Kids	Oversized	96	2026-03-09	358	6
12297	XXS	Black	Kids	Oversized	61	2026-03-22	358	6
12298	XS	Black	Kids	Oversized	81	2026-02-04	358	6
12299	S	Black	Kids	Oversized	35	2026-02-28	358	6
12300	S	Navy Blue	Maternity	Oversized	33	2026-03-09	359	2
12301	M	Navy Blue	Maternity	Oversized	21	2026-01-25	359	2
12302	L	Navy Blue	Maternity	Oversized	74	2026-03-11	359	2
12303	XL	Navy Blue	Maternity	Oversized	94	2026-02-12	359	2
12304	S	Forest Green	Maternity	Oversized	14	2026-02-03	359	2
12305	M	Forest Green	Maternity	Oversized	97	2026-01-03	359	2
12306	L	Forest Green	Maternity	Oversized	52	2026-01-15	359	2
12307	XL	Forest Green	Maternity	Oversized	51	2026-03-22	359	2
12308	OS	Forest Green	One Size	One Size	43	2026-01-07	360	9
12309	OS	Beige	One Size	One Size	93	2026-01-09	360	9
12310	S	Charcoal Grey	Adults	Slim	95	2026-03-13	361	12
12311	M	Charcoal Grey	Adults	Slim	70	2026-03-12	361	12
12312	L	Charcoal Grey	Adults	Slim	73	2026-03-17	361	12
12313	XL	Charcoal Grey	Adults	Slim	50	2026-01-10	361	12
12314	S	White	Adults	Slim	74	2026-02-19	361	12
12315	M	White	Adults	Slim	79	2026-03-07	361	12
12316	L	White	Adults	Slim	86	2026-02-18	361	12
12317	XL	White	Adults	Slim	14	2026-02-27	361	12
12318	S	Burgundy	Unisex	Slim	81	2026-03-12	362	7
12319	M	Burgundy	Unisex	Slim	89	2026-03-14	362	7
12320	L	Burgundy	Unisex	Slim	43	2026-02-08	362	7
12321	XL	Burgundy	Unisex	Slim	72	2026-02-01	362	7
12322	S	Royal Blue	Unisex	Slim	96	2026-02-07	362	7
12323	M	Royal Blue	Unisex	Slim	28	2026-03-05	362	7
12324	L	Royal Blue	Unisex	Slim	52	2026-01-09	362	7
12325	XL	Royal Blue	Unisex	Slim	70	2026-03-02	362	7
12326	S	White	Maternity	Regular	88	2026-01-16	363	1
12327	M	White	Maternity	Regular	15	2026-02-28	363	1
12328	L	White	Maternity	Regular	49	2026-02-24	363	1
12329	XL	White	Maternity	Regular	53	2026-02-03	363	1
12330	S	Forest Green	Maternity	Regular	34	2026-03-24	363	1
12331	M	Forest Green	Maternity	Regular	46	2026-03-07	363	1
12332	L	Forest Green	Maternity	Regular	65	2026-03-28	363	1
12333	XL	Forest Green	Maternity	Regular	65	2026-01-22	363	1
12334	S	Forest Green	Maternity	Oversized	50	2026-03-18	364	12
12335	M	Forest Green	Maternity	Oversized	40	2026-01-09	364	12
12336	L	Forest Green	Maternity	Oversized	18	2026-03-17	364	12
12337	XL	Forest Green	Maternity	Oversized	87	2026-03-07	364	12
12338	S	Charcoal Grey	Maternity	Oversized	35	2026-01-01	364	12
12339	M	Charcoal Grey	Maternity	Oversized	38	2026-02-25	364	12
12340	L	Charcoal Grey	Maternity	Oversized	83	2026-01-27	364	12
12341	XL	Charcoal Grey	Maternity	Oversized	50	2026-02-07	364	12
12342	S	Black	Adults	Regular	30	2026-02-12	365	3
12343	M	Black	Adults	Regular	25	2026-01-09	365	3
12344	L	Black	Adults	Regular	81	2026-03-19	365	3
12345	XL	Black	Adults	Regular	82	2026-02-22	365	3
12346	S	Beige	Adults	Regular	21	2026-01-31	365	3
12347	M	Beige	Adults	Regular	41	2026-02-06	365	3
12348	L	Beige	Adults	Regular	50	2026-01-02	365	3
12349	XL	Beige	Adults	Regular	67	2026-02-17	365	3
12350	XXS	Black	Kids	Slim	99	2026-02-13	366	9
12351	XS	Black	Kids	Slim	16	2026-03-08	366	9
12352	S	Black	Kids	Slim	93	2026-02-27	366	9
12353	XXS	Charcoal Grey	Kids	Slim	56	2026-03-27	366	9
12354	XS	Charcoal Grey	Kids	Slim	70	2026-02-16	366	9
12355	S	Charcoal Grey	Kids	Slim	63	2026-02-10	366	9
12356	S	Burgundy	Unisex	Oversized	79	2026-03-05	367	5
12357	M	Burgundy	Unisex	Oversized	24	2026-03-28	367	5
12358	L	Burgundy	Unisex	Oversized	85	2026-01-10	367	5
12359	XL	Burgundy	Unisex	Oversized	35	2026-03-04	367	5
12360	S	Beige	Unisex	Oversized	98	2026-01-19	367	5
12361	M	Beige	Unisex	Oversized	60	2026-03-25	367	5
12362	L	Beige	Unisex	Oversized	64	2026-01-01	367	5
12363	XL	Beige	Unisex	Oversized	18	2026-02-07	367	5
12364	L	Charcoal Grey	Plus Size	Slim	67	2026-01-20	368	9
12365	XL	Charcoal Grey	Plus Size	Slim	12	2026-02-27	368	9
12366	XXL	Charcoal Grey	Plus Size	Slim	32	2026-01-12	368	9
12367	L	Navy Blue	Plus Size	Slim	14	2026-01-19	368	9
12368	XL	Navy Blue	Plus Size	Slim	49	2026-01-29	368	9
12369	XXL	Navy Blue	Plus Size	Slim	54	2026-01-10	368	9
12370	S	Beige	Maternity	Slim	30	2026-03-05	369	13
12371	M	Beige	Maternity	Slim	62	2026-03-21	369	13
12372	L	Beige	Maternity	Slim	78	2026-02-19	369	13
12373	XL	Beige	Maternity	Slim	98	2026-03-01	369	13
12374	S	Black	Maternity	Slim	95	2026-03-20	369	13
12375	M	Black	Maternity	Slim	39	2026-01-08	369	13
12376	L	Black	Maternity	Slim	68	2026-02-16	369	13
12377	XL	Black	Maternity	Slim	90	2026-02-03	369	13
12378	XXS	Burgundy	Kids	Oversized	97	2026-01-19	370	5
12379	XS	Burgundy	Kids	Oversized	10	2026-01-12	370	5
12380	S	Burgundy	Kids	Oversized	62	2026-01-30	370	5
12381	XXS	Royal Blue	Kids	Oversized	40	2026-03-09	370	5
12382	XS	Royal Blue	Kids	Oversized	89	2026-03-22	370	5
12383	S	Royal Blue	Kids	Oversized	13	2026-01-25	370	5
12384	S	Royal Blue	Unisex	Regular	84	2026-01-23	371	6
12385	M	Royal Blue	Unisex	Regular	51	2026-03-10	371	6
12386	L	Royal Blue	Unisex	Regular	72	2026-01-09	371	6
12387	XL	Royal Blue	Unisex	Regular	55	2026-03-09	371	6
12388	S	Black	Unisex	Regular	24	2026-01-18	371	6
12389	M	Black	Unisex	Regular	52	2026-03-28	371	6
12390	L	Black	Unisex	Regular	32	2026-03-01	371	6
12391	XL	Black	Unisex	Regular	64	2026-01-01	371	6
12392	L	Charcoal Grey	Plus Size	Slim	36	2026-02-25	372	4
12393	XL	Charcoal Grey	Plus Size	Slim	56	2026-01-09	372	4
12394	XXL	Charcoal Grey	Plus Size	Slim	40	2026-01-18	372	4
12395	L	Black	Plus Size	Slim	62	2026-02-20	372	4
12396	XL	Black	Plus Size	Slim	97	2026-02-12	372	4
12397	XXL	Black	Plus Size	Slim	48	2026-01-04	372	4
12398	OS	Beige	One Size	One Size	90	2026-03-27	373	9
12399	OS	Burgundy	One Size	One Size	33	2026-02-27	373	9
12400	XXS	Beige	Kids	Slim	75	2026-03-02	374	11
12401	XS	Beige	Kids	Slim	60	2026-02-12	374	11
12402	S	Beige	Kids	Slim	46	2026-02-23	374	11
12403	XXS	Burgundy	Kids	Slim	67	2026-03-20	374	11
12404	XS	Burgundy	Kids	Slim	66	2026-01-21	374	11
12405	S	Burgundy	Kids	Slim	37	2026-01-29	374	11
12406	S	Forest Green	Maternity	Slim	40	2026-01-27	375	9
12407	M	Forest Green	Maternity	Slim	58	2026-03-19	375	9
12408	L	Forest Green	Maternity	Slim	67	2026-03-25	375	9
12409	XL	Forest Green	Maternity	Slim	94	2026-01-24	375	9
12410	S	Beige	Maternity	Slim	93	2026-01-30	375	9
12411	M	Beige	Maternity	Slim	32	2026-02-16	375	9
12412	L	Beige	Maternity	Slim	19	2026-01-04	375	9
12413	XL	Beige	Maternity	Slim	59	2026-02-15	375	9
12414	L	Burgundy	Plus Size	Regular	12	2026-02-11	376	4
12415	XL	Burgundy	Plus Size	Regular	21	2026-03-27	376	4
12416	XXL	Burgundy	Plus Size	Regular	25	2026-02-12	376	4
12417	L	Charcoal Grey	Plus Size	Regular	75	2026-02-05	376	4
12418	XL	Charcoal Grey	Plus Size	Regular	97	2026-01-08	376	4
12419	XXL	Charcoal Grey	Plus Size	Regular	80	2026-02-06	376	4
12420	S	Burgundy	Adults	Oversized	63	2026-03-25	377	12
12421	M	Burgundy	Adults	Oversized	66	2026-03-10	377	12
12422	L	Burgundy	Adults	Oversized	84	2026-02-14	377	12
12423	XL	Burgundy	Adults	Oversized	73	2026-02-18	377	12
12424	S	White	Adults	Oversized	52	2026-02-16	377	12
12425	M	White	Adults	Oversized	64	2026-02-25	377	12
12426	L	White	Adults	Oversized	62	2026-01-13	377	12
12427	XL	White	Adults	Oversized	75	2026-02-19	377	12
12428	L	Black	Plus Size	Slim	100	2026-02-04	378	12
12429	XL	Black	Plus Size	Slim	64	2026-02-27	378	12
12430	XXL	Black	Plus Size	Slim	37	2026-01-20	378	12
12431	L	Forest Green	Plus Size	Slim	69	2026-03-02	378	12
12432	XL	Forest Green	Plus Size	Slim	61	2026-03-14	378	12
12433	XXL	Forest Green	Plus Size	Slim	57	2026-01-19	378	12
12434	S	Burgundy	Unisex	Regular	84	2026-02-14	379	4
12435	M	Burgundy	Unisex	Regular	63	2026-03-14	379	4
12436	L	Burgundy	Unisex	Regular	32	2026-03-13	379	4
12437	XL	Burgundy	Unisex	Regular	47	2026-01-24	379	4
12438	S	Black	Unisex	Regular	78	2026-03-01	379	4
12439	M	Black	Unisex	Regular	25	2026-01-14	379	4
12440	L	Black	Unisex	Regular	45	2026-03-24	379	4
12441	XL	Black	Unisex	Regular	92	2026-02-03	379	4
12442	L	Navy Blue	Plus Size	Regular	81	2026-01-06	380	9
12443	XL	Navy Blue	Plus Size	Regular	47	2026-03-22	380	9
12444	XXL	Navy Blue	Plus Size	Regular	78	2026-03-16	380	9
12445	L	White	Plus Size	Regular	85	2026-03-14	380	9
12446	XL	White	Plus Size	Regular	42	2026-01-21	380	9
12447	XXL	White	Plus Size	Regular	63	2026-01-21	380	9
12448	S	Beige	Maternity	Oversized	30	2026-03-06	381	12
12449	M	Beige	Maternity	Oversized	32	2026-03-28	381	12
12450	L	Beige	Maternity	Oversized	13	2026-03-03	381	12
12451	XL	Beige	Maternity	Oversized	59	2026-01-08	381	12
12452	S	Burgundy	Maternity	Oversized	21	2026-02-28	381	12
12453	M	Burgundy	Maternity	Oversized	86	2026-02-27	381	12
12454	L	Burgundy	Maternity	Oversized	36	2026-01-05	381	12
12455	XL	Burgundy	Maternity	Oversized	93	2026-01-16	381	12
12456	S	Burgundy	Maternity	Oversized	34	2026-01-11	382	9
12457	M	Burgundy	Maternity	Oversized	20	2026-02-24	382	9
12458	L	Burgundy	Maternity	Oversized	71	2026-02-23	382	9
12459	XL	Burgundy	Maternity	Oversized	69	2026-02-24	382	9
12460	S	Charcoal Grey	Maternity	Oversized	61	2026-01-07	382	9
12461	M	Charcoal Grey	Maternity	Oversized	82	2026-03-03	382	9
12462	L	Charcoal Grey	Maternity	Oversized	34	2026-03-18	382	9
12463	XL	Charcoal Grey	Maternity	Oversized	50	2026-02-27	382	9
12464	L	Burgundy	Plus Size	Slim	32	2026-01-02	383	11
12465	XL	Burgundy	Plus Size	Slim	43	2026-03-25	383	11
12466	XXL	Burgundy	Plus Size	Slim	47	2026-01-25	383	11
12467	L	Forest Green	Plus Size	Slim	48	2026-02-09	383	11
12468	XL	Forest Green	Plus Size	Slim	72	2026-01-14	383	11
12469	XXL	Forest Green	Plus Size	Slim	92	2026-01-20	383	11
12470	S	Beige	Unisex	Regular	11	2026-01-21	384	4
12471	M	Beige	Unisex	Regular	67	2026-03-02	384	4
12472	L	Beige	Unisex	Regular	41	2026-01-20	384	4
12473	XL	Beige	Unisex	Regular	95	2026-03-09	384	4
12474	S	Forest Green	Unisex	Regular	37	2026-01-12	384	4
12475	M	Forest Green	Unisex	Regular	42	2026-01-17	384	4
12476	L	Forest Green	Unisex	Regular	37	2026-02-16	384	4
12477	XL	Forest Green	Unisex	Regular	55	2026-03-06	384	4
12478	S	Black	Adults	Regular	89	2026-02-11	385	1
12479	M	Black	Adults	Regular	44	2026-02-13	385	1
12480	L	Black	Adults	Regular	40	2026-01-13	385	1
12481	XL	Black	Adults	Regular	91	2026-03-03	385	1
12482	S	Navy Blue	Adults	Regular	48	2026-02-06	385	1
12483	M	Navy Blue	Adults	Regular	94	2026-03-20	385	1
12484	L	Navy Blue	Adults	Regular	30	2026-03-19	385	1
12485	XL	Navy Blue	Adults	Regular	10	2026-03-07	385	1
12486	OS	White	One Size	One Size	88	2026-01-26	386	9
12487	OS	Charcoal Grey	One Size	One Size	81	2026-01-05	386	9
12488	XXS	Charcoal Grey	Kids	Regular	15	2026-02-19	387	11
12489	XS	Charcoal Grey	Kids	Regular	48	2026-01-04	387	11
12490	S	Charcoal Grey	Kids	Regular	45	2026-02-09	387	11
12491	XXS	Beige	Kids	Regular	92	2026-02-13	387	11
12492	XS	Beige	Kids	Regular	38	2026-02-01	387	11
12493	S	Beige	Kids	Regular	79	2026-03-03	387	11
12494	XXS	Beige	Kids	Regular	80	2026-01-15	388	2
12495	XS	Beige	Kids	Regular	21	2026-01-28	388	2
12496	S	Beige	Kids	Regular	88	2026-03-07	388	2
12497	XXS	Forest Green	Kids	Regular	67	2026-02-11	388	2
12498	XS	Forest Green	Kids	Regular	88	2026-02-16	388	2
12499	S	Forest Green	Kids	Regular	84	2026-02-27	388	2
12500	S	Burgundy	Unisex	Regular	87	2026-02-01	389	9
12501	M	Burgundy	Unisex	Regular	34	2026-01-30	389	9
12502	L	Burgundy	Unisex	Regular	23	2026-03-05	389	9
12503	XL	Burgundy	Unisex	Regular	31	2026-01-01	389	9
12504	S	Navy Blue	Unisex	Regular	50	2026-03-26	389	9
12505	M	Navy Blue	Unisex	Regular	86	2026-01-19	389	9
12506	L	Navy Blue	Unisex	Regular	18	2026-03-17	389	9
12507	XL	Navy Blue	Unisex	Regular	64	2026-01-23	389	9
12508	XXS	Forest Green	Kids	Slim	31	2026-03-21	390	11
12509	XS	Forest Green	Kids	Slim	67	2026-03-23	390	11
12510	S	Forest Green	Kids	Slim	70	2026-03-03	390	11
12511	XXS	Black	Kids	Slim	20	2026-02-11	390	11
12512	XS	Black	Kids	Slim	55	2026-01-12	390	11
12513	S	Black	Kids	Slim	52	2026-03-20	390	11
12514	S	Royal Blue	Maternity	Oversized	18	2026-03-12	391	3
12515	M	Royal Blue	Maternity	Oversized	54	2026-02-12	391	3
12516	L	Royal Blue	Maternity	Oversized	69	2026-01-25	391	3
12517	XL	Royal Blue	Maternity	Oversized	62	2026-01-03	391	3
12518	S	Black	Maternity	Oversized	99	2026-02-03	391	3
12519	M	Black	Maternity	Oversized	50	2026-03-02	391	3
12520	L	Black	Maternity	Oversized	61	2026-03-06	391	3
12521	XL	Black	Maternity	Oversized	44	2026-03-09	391	3
12522	XXS	Beige	Kids	Oversized	40	2026-01-02	392	7
12523	XS	Beige	Kids	Oversized	36	2026-01-30	392	7
12524	S	Beige	Kids	Oversized	52	2026-01-19	392	7
12525	XXS	Royal Blue	Kids	Oversized	36	2026-02-02	392	7
12526	XS	Royal Blue	Kids	Oversized	50	2026-01-02	392	7
12527	S	Royal Blue	Kids	Oversized	43	2026-01-18	392	7
12528	XXS	Black	Kids	Regular	100	2026-01-30	393	7
12529	XS	Black	Kids	Regular	42	2026-02-19	393	7
12530	S	Black	Kids	Regular	22	2026-03-08	393	7
12531	XXS	Burgundy	Kids	Regular	12	2026-03-01	393	7
12532	XS	Burgundy	Kids	Regular	66	2026-01-17	393	7
12533	S	Burgundy	Kids	Regular	36	2026-02-21	393	7
12534	L	Burgundy	Plus Size	Oversized	47	2026-01-14	394	4
12535	XL	Burgundy	Plus Size	Oversized	13	2026-01-27	394	4
12536	XXL	Burgundy	Plus Size	Oversized	84	2026-02-02	394	4
12537	L	Charcoal Grey	Plus Size	Oversized	90	2026-03-09	394	4
12538	XL	Charcoal Grey	Plus Size	Oversized	21	2026-03-23	394	4
12539	XXL	Charcoal Grey	Plus Size	Oversized	72	2026-01-12	394	4
12540	S	Burgundy	Maternity	Oversized	90	2026-03-07	395	3
12541	M	Burgundy	Maternity	Oversized	90	2026-03-23	395	3
12542	L	Burgundy	Maternity	Oversized	76	2026-03-09	395	3
12543	XL	Burgundy	Maternity	Oversized	43	2026-01-31	395	3
12544	S	Charcoal Grey	Maternity	Oversized	67	2026-03-15	395	3
12545	M	Charcoal Grey	Maternity	Oversized	14	2026-03-22	395	3
12546	L	Charcoal Grey	Maternity	Oversized	92	2026-01-05	395	3
12547	XL	Charcoal Grey	Maternity	Oversized	38	2026-02-02	395	3
12548	XXS	White	Kids	Slim	33	2026-03-12	396	10
12549	XS	White	Kids	Slim	67	2026-02-24	396	10
12550	S	White	Kids	Slim	22	2026-02-12	396	10
12551	XXS	Beige	Kids	Slim	81	2026-01-15	396	10
12552	XS	Beige	Kids	Slim	17	2026-01-02	396	10
12553	S	Beige	Kids	Slim	48	2026-03-14	396	10
12554	OS	White	One Size	One Size	69	2026-02-13	397	14
12555	OS	Black	One Size	One Size	91	2026-01-10	397	14
12556	L	Black	Plus Size	Oversized	59	2026-03-20	398	7
12557	XL	Black	Plus Size	Oversized	13	2026-01-05	398	7
12558	XXL	Black	Plus Size	Oversized	76	2026-01-16	398	7
12559	L	White	Plus Size	Oversized	66	2026-03-08	398	7
12560	XL	White	Plus Size	Oversized	65	2026-03-23	398	7
12561	XXL	White	Plus Size	Oversized	19	2026-01-24	398	7
12562	S	White	Unisex	Regular	53	2026-03-14	399	13
12563	M	White	Unisex	Regular	47	2026-01-29	399	13
12564	L	White	Unisex	Regular	40	2026-01-31	399	13
12565	XL	White	Unisex	Regular	60	2026-03-23	399	13
12566	S	Burgundy	Unisex	Regular	90	2026-01-08	399	13
12567	M	Burgundy	Unisex	Regular	39	2026-02-18	399	13
12568	L	Burgundy	Unisex	Regular	36	2026-03-11	399	13
12569	XL	Burgundy	Unisex	Regular	82	2026-02-28	399	13
12570	S	Black	Unisex	Slim	39	2026-03-07	400	9
12571	M	Black	Unisex	Slim	67	2026-02-16	400	9
12572	L	Black	Unisex	Slim	97	2026-03-13	400	9
12573	XL	Black	Unisex	Slim	56	2026-01-16	400	9
12574	S	Forest Green	Unisex	Slim	93	2026-03-24	400	9
12575	M	Forest Green	Unisex	Slim	58	2026-03-09	400	9
12576	L	Forest Green	Unisex	Slim	100	2026-03-10	400	9
12577	XL	Forest Green	Unisex	Slim	36	2026-01-18	400	9
12578	XXS	Forest Green	Kids	Oversized	31	2026-01-30	401	13
12579	XS	Forest Green	Kids	Oversized	53	2026-01-17	401	13
12580	S	Forest Green	Kids	Oversized	32	2026-02-10	401	13
12581	XXS	Navy Blue	Kids	Oversized	79	2026-03-27	401	13
12582	XS	Navy Blue	Kids	Oversized	63	2026-03-23	401	13
12583	S	Navy Blue	Kids	Oversized	63	2026-01-27	401	13
12584	S	Navy Blue	Adults	Slim	37	2026-01-24	402	7
12585	M	Navy Blue	Adults	Slim	97	2026-03-26	402	7
12586	L	Navy Blue	Adults	Slim	44	2026-03-02	402	7
12587	XL	Navy Blue	Adults	Slim	30	2026-03-06	402	7
12588	S	Beige	Adults	Slim	76	2026-02-01	402	7
12589	M	Beige	Adults	Slim	55	2026-01-19	402	7
12590	L	Beige	Adults	Slim	86	2026-02-23	402	7
12591	XL	Beige	Adults	Slim	18	2026-02-22	402	7
12592	OS	White	One Size	One Size	57	2026-03-14	403	14
12593	OS	Beige	One Size	One Size	46	2026-02-22	403	14
12594	S	Forest Green	Unisex	Oversized	82	2026-01-12	404	12
12595	M	Forest Green	Unisex	Oversized	85	2026-01-06	404	12
12596	L	Forest Green	Unisex	Oversized	81	2026-03-19	404	12
12597	XL	Forest Green	Unisex	Oversized	44	2026-03-17	404	12
12598	S	Navy Blue	Unisex	Oversized	85	2026-02-09	404	12
12599	M	Navy Blue	Unisex	Oversized	72	2026-01-25	404	12
12600	L	Navy Blue	Unisex	Oversized	57	2026-02-02	404	12
12601	XL	Navy Blue	Unisex	Oversized	51	2026-03-16	404	12
12602	S	Charcoal Grey	Unisex	Oversized	34	2026-01-05	405	5
12603	M	Charcoal Grey	Unisex	Oversized	71	2026-02-07	405	5
12604	L	Charcoal Grey	Unisex	Oversized	68	2026-01-21	405	5
12605	XL	Charcoal Grey	Unisex	Oversized	21	2026-01-05	405	5
12606	S	Forest Green	Unisex	Oversized	70	2026-02-17	405	5
12607	M	Forest Green	Unisex	Oversized	60	2026-01-22	405	5
12608	L	Forest Green	Unisex	Oversized	50	2026-01-18	405	5
12609	XL	Forest Green	Unisex	Oversized	17	2026-02-24	405	5
12610	S	Forest Green	Maternity	Oversized	40	2026-01-03	406	12
12611	M	Forest Green	Maternity	Oversized	34	2026-03-02	406	12
12612	L	Forest Green	Maternity	Oversized	100	2026-01-09	406	12
12613	XL	Forest Green	Maternity	Oversized	68	2026-01-05	406	12
12614	S	Beige	Maternity	Oversized	57	2026-02-25	406	12
12615	M	Beige	Maternity	Oversized	34	2026-01-12	406	12
12616	L	Beige	Maternity	Oversized	61	2026-01-25	406	12
12617	XL	Beige	Maternity	Oversized	70	2026-02-22	406	12
12618	XXS	Black	Kids	Slim	20	2026-01-26	407	10
12619	XS	Black	Kids	Slim	68	2026-03-17	407	10
12620	S	Black	Kids	Slim	87	2026-03-26	407	10
12621	XXS	Royal Blue	Kids	Slim	87	2026-01-16	407	10
12622	XS	Royal Blue	Kids	Slim	78	2026-01-07	407	10
12623	S	Royal Blue	Kids	Slim	70	2026-01-23	407	10
12624	S	White	Maternity	Oversized	41	2026-01-31	408	12
12625	M	White	Maternity	Oversized	20	2026-01-11	408	12
12626	L	White	Maternity	Oversized	10	2026-01-04	408	12
12627	XL	White	Maternity	Oversized	91	2026-03-13	408	12
12628	S	Burgundy	Maternity	Oversized	35	2026-03-22	408	12
12629	M	Burgundy	Maternity	Oversized	10	2026-03-27	408	12
12630	L	Burgundy	Maternity	Oversized	10	2026-01-27	408	12
12631	XL	Burgundy	Maternity	Oversized	66	2026-02-19	408	12
12632	L	Burgundy	Plus Size	Slim	22	2026-01-05	409	13
12633	XL	Burgundy	Plus Size	Slim	84	2026-01-06	409	13
12634	XXL	Burgundy	Plus Size	Slim	47	2026-03-22	409	13
12635	L	Forest Green	Plus Size	Slim	10	2026-02-08	409	13
12636	XL	Forest Green	Plus Size	Slim	10	2026-01-25	409	13
12637	XXL	Forest Green	Plus Size	Slim	50	2026-02-08	409	13
12638	XXS	Black	Kids	Oversized	36	2026-01-25	410	2
12639	XS	Black	Kids	Oversized	19	2026-01-15	410	2
12640	S	Black	Kids	Oversized	76	2026-03-26	410	2
12641	XXS	Beige	Kids	Oversized	57	2026-01-27	410	2
12642	XS	Beige	Kids	Oversized	83	2026-03-24	410	2
12643	S	Beige	Kids	Oversized	36	2026-01-27	410	2
12644	S	Burgundy	Maternity	Oversized	51	2026-03-18	411	4
12645	M	Burgundy	Maternity	Oversized	76	2026-03-17	411	4
12646	L	Burgundy	Maternity	Oversized	43	2026-01-24	411	4
12647	XL	Burgundy	Maternity	Oversized	70	2026-02-13	411	4
12648	S	Royal Blue	Maternity	Oversized	97	2026-01-24	411	4
12649	M	Royal Blue	Maternity	Oversized	32	2026-02-02	411	4
12650	L	Royal Blue	Maternity	Oversized	13	2026-01-06	411	4
12651	XL	Royal Blue	Maternity	Oversized	23	2026-02-23	411	4
12652	L	Black	Plus Size	Slim	25	2026-01-26	412	12
12653	XL	Black	Plus Size	Slim	79	2026-02-26	412	12
12654	XXL	Black	Plus Size	Slim	29	2026-03-03	412	12
12655	L	Charcoal Grey	Plus Size	Slim	80	2026-03-18	412	12
12656	XL	Charcoal Grey	Plus Size	Slim	100	2026-02-15	412	12
12657	XXL	Charcoal Grey	Plus Size	Slim	70	2026-01-04	412	12
12658	S	Black	Maternity	Slim	26	2026-01-08	413	2
12659	M	Black	Maternity	Slim	68	2026-01-01	413	2
12660	L	Black	Maternity	Slim	95	2026-01-11	413	2
12661	XL	Black	Maternity	Slim	85	2026-01-18	413	2
12662	S	Beige	Maternity	Slim	98	2026-01-10	413	2
12663	M	Beige	Maternity	Slim	42	2026-01-31	413	2
12664	L	Beige	Maternity	Slim	71	2026-03-05	413	2
12665	XL	Beige	Maternity	Slim	72	2026-02-11	413	2
12666	S	Forest Green	Adults	Oversized	67	2026-01-07	414	1
12667	M	Forest Green	Adults	Oversized	92	2026-03-11	414	1
12668	L	Forest Green	Adults	Oversized	89	2026-03-09	414	1
12669	XL	Forest Green	Adults	Oversized	57	2026-02-06	414	1
12670	S	Charcoal Grey	Adults	Oversized	14	2026-01-06	414	1
12671	M	Charcoal Grey	Adults	Oversized	14	2026-03-19	414	1
12672	L	Charcoal Grey	Adults	Oversized	73	2026-03-23	414	1
12673	XL	Charcoal Grey	Adults	Oversized	75	2026-02-07	414	1
12674	S	White	Maternity	Oversized	43	2026-01-28	415	5
12675	M	White	Maternity	Oversized	71	2026-03-17	415	5
12676	L	White	Maternity	Oversized	37	2026-02-03	415	5
12677	XL	White	Maternity	Oversized	62	2026-01-06	415	5
12678	S	Charcoal Grey	Maternity	Oversized	51	2026-03-14	415	5
12679	M	Charcoal Grey	Maternity	Oversized	83	2026-03-05	415	5
12680	L	Charcoal Grey	Maternity	Oversized	96	2026-02-27	415	5
12681	XL	Charcoal Grey	Maternity	Oversized	27	2026-02-16	415	5
12682	S	Black	Maternity	Regular	47	2026-03-02	416	11
12683	M	Black	Maternity	Regular	94	2026-02-25	416	11
12684	L	Black	Maternity	Regular	76	2026-02-25	416	11
12685	XL	Black	Maternity	Regular	15	2026-01-08	416	11
12686	S	Burgundy	Maternity	Regular	61	2026-03-25	416	11
12687	M	Burgundy	Maternity	Regular	68	2026-03-18	416	11
12688	L	Burgundy	Maternity	Regular	66	2026-02-19	416	11
12689	XL	Burgundy	Maternity	Regular	42	2026-03-07	416	11
12690	40	Charcoal Grey	Men	Wide Fit	66	2026-01-17	417	8
12691	41	Charcoal Grey	Men	Wide Fit	85	2026-03-10	417	8
12692	42	Charcoal Grey	Men	Wide Fit	63	2026-01-04	417	8
12693	43	Charcoal Grey	Men	Wide Fit	52	2026-03-24	417	8
12694	44	Charcoal Grey	Men	Wide Fit	39	2026-02-18	417	8
12695	40	Forest Green	Men	Wide Fit	26	2026-01-18	417	8
12696	41	Forest Green	Men	Wide Fit	59	2026-01-07	417	8
12697	42	Forest Green	Men	Wide Fit	68	2026-01-09	417	8
12698	43	Forest Green	Men	Wide Fit	68	2026-02-01	417	8
12699	44	Forest Green	Men	Wide Fit	37	2026-01-29	417	8
12700	S	Black	Unisex	Slim	69	2026-01-08	418	1
12701	M	Black	Unisex	Slim	59	2026-03-11	418	1
12702	L	Black	Unisex	Slim	24	2026-01-24	418	1
12703	XL	Black	Unisex	Slim	62	2026-01-18	418	1
12704	S	Charcoal Grey	Unisex	Slim	19	2026-02-24	418	1
12705	M	Charcoal Grey	Unisex	Slim	72	2026-01-22	418	1
12706	L	Charcoal Grey	Unisex	Slim	66	2026-03-03	418	1
12707	XL	Charcoal Grey	Unisex	Slim	13	2026-02-20	418	1
12708	S	Royal Blue	Maternity	Slim	46	2026-03-01	419	3
12709	M	Royal Blue	Maternity	Slim	14	2026-01-08	419	3
12710	L	Royal Blue	Maternity	Slim	29	2026-02-26	419	3
12711	XL	Royal Blue	Maternity	Slim	42	2026-02-17	419	3
12712	S	Burgundy	Maternity	Slim	45	2026-02-26	419	3
12713	M	Burgundy	Maternity	Slim	99	2026-03-13	419	3
12714	L	Burgundy	Maternity	Slim	86	2026-02-07	419	3
12715	XL	Burgundy	Maternity	Slim	32	2026-02-13	419	3
12716	S	White	Maternity	Slim	29	2026-03-10	420	1
12717	M	White	Maternity	Slim	40	2026-03-12	420	1
12718	L	White	Maternity	Slim	99	2026-02-14	420	1
12719	XL	White	Maternity	Slim	94	2026-03-16	420	1
12720	S	Burgundy	Maternity	Slim	81	2026-02-10	420	1
12721	M	Burgundy	Maternity	Slim	55	2026-01-30	420	1
12722	L	Burgundy	Maternity	Slim	44	2026-03-02	420	1
12723	XL	Burgundy	Maternity	Slim	14	2026-03-08	420	1
12724	L	Navy Blue	Plus Size	Slim	26	2026-02-20	421	3
12725	XL	Navy Blue	Plus Size	Slim	26	2026-01-14	421	3
12726	XXL	Navy Blue	Plus Size	Slim	31	2026-01-08	421	3
12727	L	Burgundy	Plus Size	Slim	100	2026-01-06	421	3
12728	XL	Burgundy	Plus Size	Slim	30	2026-01-09	421	3
12729	XXL	Burgundy	Plus Size	Slim	42	2026-03-27	421	3
12730	S	Charcoal Grey	Adults	Oversized	32	2026-01-20	422	4
12731	M	Charcoal Grey	Adults	Oversized	48	2026-02-16	422	4
12732	L	Charcoal Grey	Adults	Oversized	45	2026-02-06	422	4
12733	XL	Charcoal Grey	Adults	Oversized	81	2026-03-02	422	4
12734	S	Royal Blue	Adults	Oversized	37	2026-02-11	422	4
12735	M	Royal Blue	Adults	Oversized	53	2026-01-29	422	4
12736	L	Royal Blue	Adults	Oversized	69	2026-02-16	422	4
12737	XL	Royal Blue	Adults	Oversized	47	2026-03-03	422	4
12738	XXS	Navy Blue	Kids	Slim	68	2026-02-01	423	12
12739	XS	Navy Blue	Kids	Slim	69	2026-01-18	423	12
12740	S	Navy Blue	Kids	Slim	73	2026-01-15	423	12
12741	XXS	Burgundy	Kids	Slim	25	2026-03-10	423	12
12742	XS	Burgundy	Kids	Slim	41	2026-03-07	423	12
12743	S	Burgundy	Kids	Slim	60	2026-02-28	423	12
12744	S	Burgundy	Unisex	Oversized	20	2026-01-03	424	13
12745	M	Burgundy	Unisex	Oversized	95	2026-03-24	424	13
12746	L	Burgundy	Unisex	Oversized	31	2026-03-17	424	13
12747	XL	Burgundy	Unisex	Oversized	54	2026-02-25	424	13
12748	S	Royal Blue	Unisex	Oversized	11	2026-03-24	424	13
12749	M	Royal Blue	Unisex	Oversized	33	2026-03-07	424	13
12750	L	Royal Blue	Unisex	Oversized	96	2026-03-04	424	13
12751	XL	Royal Blue	Unisex	Oversized	48	2026-01-27	424	13
12752	XXS	Beige	Kids	Regular	77	2026-02-06	425	3
12753	XS	Beige	Kids	Regular	14	2026-03-19	425	3
12754	S	Beige	Kids	Regular	69	2026-03-20	425	3
12755	XXS	White	Kids	Regular	92	2026-02-26	425	3
12756	XS	White	Kids	Regular	75	2026-01-19	425	3
12757	S	White	Kids	Regular	25	2026-01-16	425	3
12758	OS	Burgundy	One Size	One Size	85	2026-01-31	426	15
12759	OS	Royal Blue	One Size	One Size	30	2026-01-26	426	15
12760	XXS	Navy Blue	Kids	Regular	40	2026-02-27	427	4
12761	XS	Navy Blue	Kids	Regular	10	2026-01-07	427	4
12762	S	Navy Blue	Kids	Regular	40	2026-01-31	427	4
12763	XXS	Beige	Kids	Regular	91	2026-01-02	427	4
12764	XS	Beige	Kids	Regular	43	2026-03-01	427	4
12765	S	Beige	Kids	Regular	28	2026-01-04	427	4
12766	XXS	Beige	Kids	Slim	16	2026-01-07	428	3
12767	XS	Beige	Kids	Slim	57	2026-02-17	428	3
12768	S	Beige	Kids	Slim	77	2026-01-19	428	3
12769	XXS	Royal Blue	Kids	Slim	72	2026-01-12	428	3
12770	XS	Royal Blue	Kids	Slim	12	2026-03-11	428	3
12771	S	Royal Blue	Kids	Slim	67	2026-01-02	428	3
12772	S	Black	Unisex	Slim	99	2026-03-24	429	4
12773	M	Black	Unisex	Slim	40	2026-02-27	429	4
12774	L	Black	Unisex	Slim	40	2026-01-13	429	4
12775	XL	Black	Unisex	Slim	62	2026-02-04	429	4
12776	S	Beige	Unisex	Slim	17	2026-03-18	429	4
12777	M	Beige	Unisex	Slim	47	2026-03-03	429	4
12778	L	Beige	Unisex	Slim	91	2026-02-02	429	4
12779	XL	Beige	Unisex	Slim	80	2026-02-17	429	4
12780	S	Beige	Unisex	Slim	51	2026-02-21	430	4
12781	M	Beige	Unisex	Slim	96	2026-02-24	430	4
12782	L	Beige	Unisex	Slim	11	2026-03-18	430	4
12783	XL	Beige	Unisex	Slim	27	2026-01-18	430	4
12784	S	Burgundy	Unisex	Slim	17	2026-01-22	430	4
12785	M	Burgundy	Unisex	Slim	25	2026-01-01	430	4
12786	L	Burgundy	Unisex	Slim	19	2026-01-31	430	4
12787	XL	Burgundy	Unisex	Slim	32	2026-01-06	430	4
12788	OS	Charcoal Grey	One Size	One Size	74	2026-01-01	431	9
12789	OS	Forest Green	One Size	One Size	56	2026-01-15	431	9
12790	L	Black	Plus Size	Regular	78	2026-02-05	432	2
12791	XL	Black	Plus Size	Regular	59	2026-03-24	432	2
12792	XXL	Black	Plus Size	Regular	42	2026-02-20	432	2
12793	L	Burgundy	Plus Size	Regular	44	2026-02-09	432	2
12794	XL	Burgundy	Plus Size	Regular	99	2026-01-18	432	2
12795	XXL	Burgundy	Plus Size	Regular	27	2026-02-03	432	2
12796	S	Navy Blue	Maternity	Slim	43	2026-02-01	433	12
12797	M	Navy Blue	Maternity	Slim	41	2026-03-23	433	12
12798	L	Navy Blue	Maternity	Slim	75	2026-01-21	433	12
12799	XL	Navy Blue	Maternity	Slim	73	2026-03-04	433	12
12800	S	Royal Blue	Maternity	Slim	48	2026-01-22	433	12
12801	M	Royal Blue	Maternity	Slim	87	2026-01-18	433	12
12802	L	Royal Blue	Maternity	Slim	78	2026-01-23	433	12
12803	XL	Royal Blue	Maternity	Slim	71	2026-03-10	433	12
12804	OS	Charcoal Grey	One Size	One Size	15	2026-02-22	434	9
12805	OS	White	One Size	One Size	68	2026-03-11	434	9
12806	S	Royal Blue	Adults	Regular	18	2026-01-02	435	5
12807	M	Royal Blue	Adults	Regular	46	2026-01-01	435	5
12808	L	Royal Blue	Adults	Regular	13	2026-01-16	435	5
12809	XL	Royal Blue	Adults	Regular	72	2026-01-28	435	5
12810	S	Charcoal Grey	Adults	Regular	64	2026-01-18	435	5
12811	M	Charcoal Grey	Adults	Regular	45	2026-02-24	435	5
12812	L	Charcoal Grey	Adults	Regular	33	2026-01-26	435	5
12813	XL	Charcoal Grey	Adults	Regular	59	2026-02-11	435	5
12814	S	Black	Adults	Oversized	87	2026-03-26	436	5
12815	M	Black	Adults	Oversized	27	2026-01-18	436	5
12816	L	Black	Adults	Oversized	29	2026-02-08	436	5
12817	XL	Black	Adults	Oversized	55	2026-01-03	436	5
12818	S	Beige	Adults	Oversized	53	2026-03-14	436	5
12819	M	Beige	Adults	Oversized	19	2026-01-05	436	5
12820	L	Beige	Adults	Oversized	13	2026-03-14	436	5
12821	XL	Beige	Adults	Oversized	41	2026-01-26	436	5
12822	OS	Royal Blue	One Size	One Size	15	2026-01-31	437	15
12823	OS	Black	One Size	One Size	99	2026-01-04	437	15
12824	S	Black	Maternity	Slim	74	2026-02-09	438	5
12825	M	Black	Maternity	Slim	21	2026-01-16	438	5
12826	L	Black	Maternity	Slim	72	2026-01-06	438	5
12827	XL	Black	Maternity	Slim	56	2026-01-12	438	5
12828	S	Forest Green	Maternity	Slim	44	2026-01-06	438	5
12829	M	Forest Green	Maternity	Slim	64	2026-02-26	438	5
12830	L	Forest Green	Maternity	Slim	67	2026-02-12	438	5
12831	XL	Forest Green	Maternity	Slim	71	2026-02-01	438	5
12832	S	Royal Blue	Adults	Regular	55	2026-02-01	439	11
12833	M	Royal Blue	Adults	Regular	35	2026-02-01	439	11
12834	L	Royal Blue	Adults	Regular	48	2026-02-11	439	11
12835	XL	Royal Blue	Adults	Regular	72	2026-03-05	439	11
12836	S	Charcoal Grey	Adults	Regular	41	2026-02-28	439	11
12837	M	Charcoal Grey	Adults	Regular	80	2026-02-25	439	11
12838	L	Charcoal Grey	Adults	Regular	73	2026-01-30	439	11
12839	XL	Charcoal Grey	Adults	Regular	40	2026-02-15	439	11
12840	XXS	Charcoal Grey	Kids	Oversized	15	2026-01-04	440	5
12841	XS	Charcoal Grey	Kids	Oversized	30	2026-02-10	440	5
12842	S	Charcoal Grey	Kids	Oversized	82	2026-03-15	440	5
12843	XXS	Black	Kids	Oversized	46	2026-03-16	440	5
12844	XS	Black	Kids	Oversized	97	2026-03-11	440	5
12845	S	Black	Kids	Oversized	100	2026-02-07	440	5
12846	S	Beige	Adults	Slim	70	2026-03-02	441	10
12847	M	Beige	Adults	Slim	75	2026-01-04	441	10
12848	L	Beige	Adults	Slim	85	2026-01-16	441	10
12849	XL	Beige	Adults	Slim	13	2026-02-09	441	10
12850	S	White	Adults	Slim	83	2026-01-26	441	10
12851	M	White	Adults	Slim	96	2026-01-11	441	10
12852	L	White	Adults	Slim	97	2026-01-16	441	10
12853	XL	White	Adults	Slim	85	2026-03-16	441	10
12854	L	Royal Blue	Plus Size	Slim	36	2026-02-11	442	12
12855	XL	Royal Blue	Plus Size	Slim	50	2026-01-11	442	12
12856	XXL	Royal Blue	Plus Size	Slim	82	2026-01-22	442	12
12857	L	Forest Green	Plus Size	Slim	11	2026-02-07	442	12
12858	XL	Forest Green	Plus Size	Slim	55	2026-01-26	442	12
12859	XXL	Forest Green	Plus Size	Slim	81	2026-03-14	442	12
12860	S	Navy Blue	Maternity	Slim	21	2026-02-02	443	12
12861	M	Navy Blue	Maternity	Slim	74	2026-03-22	443	12
12862	L	Navy Blue	Maternity	Slim	17	2026-01-09	443	12
12863	XL	Navy Blue	Maternity	Slim	88	2026-03-07	443	12
12864	S	Royal Blue	Maternity	Slim	14	2026-01-02	443	12
12865	M	Royal Blue	Maternity	Slim	46	2026-02-09	443	12
12866	L	Royal Blue	Maternity	Slim	32	2026-03-15	443	12
12867	XL	Royal Blue	Maternity	Slim	52	2026-01-27	443	12
12868	S	White	Unisex	Oversized	99	2026-02-03	444	12
12869	M	White	Unisex	Oversized	43	2026-03-19	444	12
12870	L	White	Unisex	Oversized	46	2026-02-25	444	12
12871	XL	White	Unisex	Oversized	66	2026-01-22	444	12
12872	S	Navy Blue	Unisex	Oversized	63	2026-01-17	444	12
12873	M	Navy Blue	Unisex	Oversized	69	2026-03-26	444	12
12874	L	Navy Blue	Unisex	Oversized	62	2026-01-19	444	12
12875	XL	Navy Blue	Unisex	Oversized	91	2026-03-26	444	12
12876	XXS	Forest Green	Kids	Slim	88	2026-02-16	445	4
12877	XS	Forest Green	Kids	Slim	14	2026-02-08	445	4
12878	S	Forest Green	Kids	Slim	34	2026-02-10	445	4
12879	XXS	Navy Blue	Kids	Slim	16	2026-02-02	445	4
12880	XS	Navy Blue	Kids	Slim	76	2026-02-22	445	4
12881	S	Navy Blue	Kids	Slim	26	2026-01-25	445	4
12882	S	Royal Blue	Maternity	Regular	31	2026-02-01	446	4
12883	M	Royal Blue	Maternity	Regular	46	2026-01-19	446	4
12884	L	Royal Blue	Maternity	Regular	39	2026-02-05	446	4
12885	XL	Royal Blue	Maternity	Regular	50	2026-01-26	446	4
12886	S	Beige	Maternity	Regular	17	2026-01-28	446	4
12887	M	Beige	Maternity	Regular	33	2026-03-07	446	4
12888	L	Beige	Maternity	Regular	38	2026-02-08	446	4
12889	XL	Beige	Maternity	Regular	97	2026-01-01	446	4
12890	S	Charcoal Grey	Adults	Regular	69	2026-02-27	447	4
12891	M	Charcoal Grey	Adults	Regular	44	2026-02-12	447	4
12892	L	Charcoal Grey	Adults	Regular	45	2026-03-19	447	4
12893	XL	Charcoal Grey	Adults	Regular	46	2026-02-04	447	4
12894	S	Black	Adults	Regular	71	2026-03-06	447	4
12895	M	Black	Adults	Regular	100	2026-02-19	447	4
12896	L	Black	Adults	Regular	70	2026-01-15	447	4
12897	XL	Black	Adults	Regular	61	2026-02-19	447	4
12898	S	Beige	Unisex	Slim	30	2026-03-08	448	11
12899	M	Beige	Unisex	Slim	83	2026-03-02	448	11
12900	L	Beige	Unisex	Slim	65	2026-01-14	448	11
12901	XL	Beige	Unisex	Slim	48	2026-03-25	448	11
12902	S	Burgundy	Unisex	Slim	58	2026-03-18	448	11
12903	M	Burgundy	Unisex	Slim	31	2026-01-31	448	11
12904	L	Burgundy	Unisex	Slim	77	2026-02-02	448	11
12905	XL	Burgundy	Unisex	Slim	92	2026-01-14	448	11
12906	S	White	Adults	Slim	70	2026-01-29	449	4
12907	M	White	Adults	Slim	39	2026-02-19	449	4
12908	L	White	Adults	Slim	77	2026-01-10	449	4
12909	XL	White	Adults	Slim	44	2026-02-21	449	4
12910	S	Beige	Adults	Slim	37	2026-01-23	449	4
12911	M	Beige	Adults	Slim	28	2026-02-17	449	4
12912	L	Beige	Adults	Slim	18	2026-02-09	449	4
12913	XL	Beige	Adults	Slim	74	2026-03-17	449	4
12914	L	Forest Green	Plus Size	Regular	81	2026-03-10	450	12
12915	XL	Forest Green	Plus Size	Regular	62	2026-03-17	450	12
12916	XXL	Forest Green	Plus Size	Regular	13	2026-02-23	450	12
12917	L	White	Plus Size	Regular	72	2026-01-17	450	12
12918	XL	White	Plus Size	Regular	63	2026-03-13	450	12
12919	XXL	White	Plus Size	Regular	15	2026-03-26	450	12
12920	S	Navy Blue	Maternity	Regular	12	2026-02-12	451	2
12921	M	Navy Blue	Maternity	Regular	79	2026-03-03	451	2
12922	L	Navy Blue	Maternity	Regular	93	2026-03-21	451	2
12923	XL	Navy Blue	Maternity	Regular	56	2026-02-05	451	2
12924	S	Charcoal Grey	Maternity	Regular	77	2026-01-06	451	2
12925	M	Charcoal Grey	Maternity	Regular	74	2026-01-10	451	2
12926	L	Charcoal Grey	Maternity	Regular	100	2026-02-25	451	2
12927	XL	Charcoal Grey	Maternity	Regular	15	2026-02-23	451	2
12928	S	White	Unisex	Regular	43	2026-01-18	452	13
12929	M	White	Unisex	Regular	22	2026-03-23	452	13
12930	L	White	Unisex	Regular	57	2026-03-24	452	13
12931	XL	White	Unisex	Regular	90	2026-01-17	452	13
12932	S	Royal Blue	Unisex	Regular	24	2026-03-07	452	13
12933	M	Royal Blue	Unisex	Regular	11	2026-03-21	452	13
12934	L	Royal Blue	Unisex	Regular	34	2026-03-10	452	13
12935	XL	Royal Blue	Unisex	Regular	34	2026-03-23	452	13
12936	S	White	Adults	Slim	80	2026-02-18	453	2
12937	M	White	Adults	Slim	30	2026-02-04	453	2
12938	L	White	Adults	Slim	96	2026-03-05	453	2
12939	XL	White	Adults	Slim	18	2026-03-14	453	2
12940	S	Royal Blue	Adults	Slim	71	2026-01-17	453	2
12941	M	Royal Blue	Adults	Slim	99	2026-03-07	453	2
12942	L	Royal Blue	Adults	Slim	16	2026-02-02	453	2
12943	XL	Royal Blue	Adults	Slim	77	2026-03-24	453	2
12944	S	Burgundy	Maternity	Slim	45	2026-01-28	454	11
12945	M	Burgundy	Maternity	Slim	35	2026-01-17	454	11
12946	L	Burgundy	Maternity	Slim	30	2026-01-25	454	11
12947	XL	Burgundy	Maternity	Slim	89	2026-03-10	454	11
12948	S	Beige	Maternity	Slim	58	2026-03-13	454	11
12949	M	Beige	Maternity	Slim	32	2026-01-10	454	11
12950	L	Beige	Maternity	Slim	63	2026-03-04	454	11
12951	XL	Beige	Maternity	Slim	78	2026-02-07	454	11
12952	S	Beige	Unisex	Oversized	99	2026-01-27	455	13
12953	M	Beige	Unisex	Oversized	15	2026-01-31	455	13
12954	L	Beige	Unisex	Oversized	65	2026-02-20	455	13
12955	XL	Beige	Unisex	Oversized	66	2026-02-01	455	13
12956	S	Forest Green	Unisex	Oversized	57	2026-02-14	455	13
12957	M	Forest Green	Unisex	Oversized	33	2026-01-24	455	13
12958	L	Forest Green	Unisex	Oversized	22	2026-02-10	455	13
12959	XL	Forest Green	Unisex	Oversized	59	2026-02-05	455	13
12960	S	Black	Unisex	Slim	58	2026-02-05	456	10
12961	M	Black	Unisex	Slim	69	2026-03-10	456	10
12962	L	Black	Unisex	Slim	66	2026-01-26	456	10
12963	XL	Black	Unisex	Slim	34	2026-01-04	456	10
12964	S	Forest Green	Unisex	Slim	12	2026-03-09	456	10
12965	M	Forest Green	Unisex	Slim	88	2026-01-20	456	10
12966	L	Forest Green	Unisex	Slim	28	2026-03-28	456	10
12967	XL	Forest Green	Unisex	Slim	22	2026-01-15	456	10
12968	L	Beige	Plus Size	Slim	82	2026-02-28	457	3
12969	XL	Beige	Plus Size	Slim	97	2026-03-02	457	3
12970	XXL	Beige	Plus Size	Slim	36	2026-03-07	457	3
12971	L	Burgundy	Plus Size	Slim	18	2026-02-15	457	3
12972	XL	Burgundy	Plus Size	Slim	53	2026-03-22	457	3
12973	XXL	Burgundy	Plus Size	Slim	54	2026-03-19	457	3
12974	L	Forest Green	Plus Size	Slim	36	2026-01-09	458	10
12975	XL	Forest Green	Plus Size	Slim	92	2026-03-15	458	10
12976	XXL	Forest Green	Plus Size	Slim	51	2026-01-18	458	10
12977	L	Beige	Plus Size	Slim	15	2026-02-15	458	10
12978	XL	Beige	Plus Size	Slim	59	2026-01-24	458	10
12979	XXL	Beige	Plus Size	Slim	31	2026-02-21	458	10
12980	XXS	Forest Green	Kids	Oversized	34	2026-02-28	459	5
12981	XS	Forest Green	Kids	Oversized	84	2026-03-19	459	5
12982	S	Forest Green	Kids	Oversized	56	2026-01-21	459	5
12983	XXS	Burgundy	Kids	Oversized	35	2026-01-16	459	5
12984	XS	Burgundy	Kids	Oversized	10	2026-03-26	459	5
12985	S	Burgundy	Kids	Oversized	39	2026-01-31	459	5
12986	S	Royal Blue	Maternity	Regular	33	2026-02-16	460	2
12987	M	Royal Blue	Maternity	Regular	89	2026-01-02	460	2
12988	L	Royal Blue	Maternity	Regular	89	2026-03-02	460	2
12989	XL	Royal Blue	Maternity	Regular	86	2026-03-20	460	2
12990	S	Charcoal Grey	Maternity	Regular	27	2026-02-06	460	2
12991	M	Charcoal Grey	Maternity	Regular	76	2026-01-04	460	2
12992	L	Charcoal Grey	Maternity	Regular	26	2026-02-05	460	2
12993	XL	Charcoal Grey	Maternity	Regular	86	2026-01-01	460	2
12994	22	Forest Green	Kids	Standard Fit	22	2026-01-26	461	8
12995	23	Forest Green	Kids	Standard Fit	12	2026-02-21	461	8
12996	24	Forest Green	Kids	Standard Fit	34	2026-02-28	461	8
12997	25	Forest Green	Kids	Standard Fit	65	2026-01-19	461	8
12998	26	Forest Green	Kids	Standard Fit	41	2026-01-03	461	8
12999	22	Navy Blue	Kids	Standard Fit	20	2026-01-27	461	8
13000	23	Navy Blue	Kids	Standard Fit	27	2026-01-24	461	8
13001	24	Navy Blue	Kids	Standard Fit	93	2026-03-04	461	8
13002	25	Navy Blue	Kids	Standard Fit	85	2026-01-11	461	8
13003	26	Navy Blue	Kids	Standard Fit	80	2026-02-21	461	8
13004	S	Beige	Maternity	Regular	18	2026-02-02	462	13
13005	M	Beige	Maternity	Regular	61	2026-01-02	462	13
13006	L	Beige	Maternity	Regular	82	2026-02-13	462	13
13007	XL	Beige	Maternity	Regular	25	2026-02-10	462	13
13008	S	White	Maternity	Regular	27	2026-03-23	462	13
13009	M	White	Maternity	Regular	42	2026-01-15	462	13
13010	L	White	Maternity	Regular	62	2026-02-20	462	13
13011	XL	White	Maternity	Regular	83	2026-02-16	462	13
13012	S	Beige	Adults	Slim	83	2026-01-12	463	7
13013	M	Beige	Adults	Slim	82	2026-03-05	463	7
13014	L	Beige	Adults	Slim	45	2026-01-30	463	7
13015	XL	Beige	Adults	Slim	50	2026-03-22	463	7
13016	S	Royal Blue	Adults	Slim	82	2026-01-05	463	7
13017	M	Royal Blue	Adults	Slim	89	2026-03-21	463	7
13018	L	Royal Blue	Adults	Slim	96	2026-02-16	463	7
13019	XL	Royal Blue	Adults	Slim	22	2026-01-07	463	7
13020	S	Navy Blue	Maternity	Oversized	47	2026-03-17	464	3
13021	M	Navy Blue	Maternity	Oversized	78	2026-02-28	464	3
13022	L	Navy Blue	Maternity	Oversized	92	2026-01-30	464	3
13023	XL	Navy Blue	Maternity	Oversized	89	2026-01-15	464	3
13024	S	Charcoal Grey	Maternity	Oversized	63	2026-03-13	464	3
13025	M	Charcoal Grey	Maternity	Oversized	52	2026-03-16	464	3
13026	L	Charcoal Grey	Maternity	Oversized	85	2026-02-06	464	3
13027	XL	Charcoal Grey	Maternity	Oversized	58	2026-03-24	464	3
13028	S	Beige	Adults	Regular	73	2026-03-26	465	2
13029	M	Beige	Adults	Regular	14	2026-03-06	465	2
13030	L	Beige	Adults	Regular	88	2026-01-09	465	2
13031	XL	Beige	Adults	Regular	31	2026-03-01	465	2
13032	S	Charcoal Grey	Adults	Regular	95	2026-01-09	465	2
13033	M	Charcoal Grey	Adults	Regular	61	2026-01-16	465	2
13034	L	Charcoal Grey	Adults	Regular	56	2026-02-23	465	2
13035	XL	Charcoal Grey	Adults	Regular	60	2026-03-13	465	2
13036	L	Burgundy	Plus Size	Slim	29	2026-03-12	466	12
13037	XL	Burgundy	Plus Size	Slim	19	2026-01-13	466	12
13038	XXL	Burgundy	Plus Size	Slim	80	2026-01-29	466	12
13039	L	Charcoal Grey	Plus Size	Slim	49	2026-03-02	466	12
13040	XL	Charcoal Grey	Plus Size	Slim	57	2026-02-17	466	12
13041	XXL	Charcoal Grey	Plus Size	Slim	27	2026-01-02	466	12
13042	XXS	Royal Blue	Kids	Regular	29	2026-02-25	467	9
13043	XS	Royal Blue	Kids	Regular	29	2026-03-16	467	9
13044	S	Royal Blue	Kids	Regular	76	2026-03-22	467	9
13045	XXS	Black	Kids	Regular	20	2026-02-27	467	9
13046	XS	Black	Kids	Regular	54	2026-01-08	467	9
13047	S	Black	Kids	Regular	55	2026-03-13	467	9
13048	S	Forest Green	Adults	Oversized	57	2026-03-20	468	3
13049	M	Forest Green	Adults	Oversized	67	2026-02-18	468	3
13050	L	Forest Green	Adults	Oversized	86	2026-02-10	468	3
13051	XL	Forest Green	Adults	Oversized	52	2026-01-27	468	3
13052	S	Charcoal Grey	Adults	Oversized	82	2026-02-13	468	3
13053	M	Charcoal Grey	Adults	Oversized	82	2026-02-10	468	3
13054	L	Charcoal Grey	Adults	Oversized	74	2026-02-08	468	3
13055	XL	Charcoal Grey	Adults	Oversized	16	2026-03-21	468	3
13056	S	Royal Blue	Unisex	Slim	75	2026-03-20	469	4
13057	M	Royal Blue	Unisex	Slim	22	2026-02-15	469	4
13058	L	Royal Blue	Unisex	Slim	61	2026-03-02	469	4
13059	XL	Royal Blue	Unisex	Slim	26	2026-03-27	469	4
13060	S	Charcoal Grey	Unisex	Slim	41	2026-02-27	469	4
13061	M	Charcoal Grey	Unisex	Slim	53	2026-02-01	469	4
13062	L	Charcoal Grey	Unisex	Slim	14	2026-01-29	469	4
13063	XL	Charcoal Grey	Unisex	Slim	41	2026-01-26	469	4
13064	L	Forest Green	Plus Size	Oversized	43	2026-02-14	470	6
13065	XL	Forest Green	Plus Size	Oversized	43	2026-01-05	470	6
13066	XXL	Forest Green	Plus Size	Oversized	51	2026-02-24	470	6
13067	L	Charcoal Grey	Plus Size	Oversized	76	2026-01-22	470	6
13068	XL	Charcoal Grey	Plus Size	Oversized	53	2026-01-27	470	6
13069	XXL	Charcoal Grey	Plus Size	Oversized	60	2026-02-06	470	6
13070	S	Burgundy	Unisex	Oversized	66	2026-03-09	471	4
13071	M	Burgundy	Unisex	Oversized	59	2026-03-25	471	4
13072	L	Burgundy	Unisex	Oversized	86	2026-02-04	471	4
13073	XL	Burgundy	Unisex	Oversized	82	2026-03-21	471	4
13074	S	Charcoal Grey	Unisex	Oversized	17	2026-02-15	471	4
13075	M	Charcoal Grey	Unisex	Oversized	63	2026-01-05	471	4
13076	L	Charcoal Grey	Unisex	Oversized	42	2026-01-04	471	4
13077	XL	Charcoal Grey	Unisex	Oversized	34	2026-02-03	471	4
13078	S	White	Adults	Oversized	75	2026-01-06	472	10
13079	M	White	Adults	Oversized	72	2026-02-01	472	10
13080	L	White	Adults	Oversized	21	2026-03-11	472	10
13081	XL	White	Adults	Oversized	10	2026-02-05	472	10
13082	S	Black	Adults	Oversized	58	2026-02-07	472	10
13083	M	Black	Adults	Oversized	19	2026-02-06	472	10
13084	L	Black	Adults	Oversized	92	2026-02-27	472	10
13085	XL	Black	Adults	Oversized	79	2026-02-12	472	10
13086	16	Navy Blue	Infants	Wide Fit	98	2026-01-23	473	8
13087	17	Navy Blue	Infants	Wide Fit	16	2026-03-06	473	8
13088	18	Navy Blue	Infants	Wide Fit	23	2026-01-06	473	8
13089	19	Navy Blue	Infants	Wide Fit	40	2026-01-05	473	8
13090	20	Navy Blue	Infants	Wide Fit	41	2026-01-16	473	8
13091	16	White	Infants	Wide Fit	19	2026-02-02	473	8
13092	17	White	Infants	Wide Fit	53	2026-03-18	473	8
13093	18	White	Infants	Wide Fit	37	2026-02-09	473	8
13094	19	White	Infants	Wide Fit	87	2026-03-14	473	8
13095	20	White	Infants	Wide Fit	45	2026-01-03	473	8
13096	XXS	Navy Blue	Kids	Slim	73	2026-01-30	474	12
13097	XS	Navy Blue	Kids	Slim	61	2026-02-11	474	12
13098	S	Navy Blue	Kids	Slim	13	2026-02-03	474	12
13099	XXS	Forest Green	Kids	Slim	48	2026-01-08	474	12
13100	XS	Forest Green	Kids	Slim	13	2026-03-19	474	12
13101	S	Forest Green	Kids	Slim	13	2026-03-16	474	12
13102	L	White	Plus Size	Slim	35	2026-01-12	475	1
13103	XL	White	Plus Size	Slim	24	2026-03-22	475	1
13104	XXL	White	Plus Size	Slim	86	2026-02-12	475	1
13105	L	Forest Green	Plus Size	Slim	45	2026-03-02	475	1
13106	XL	Forest Green	Plus Size	Slim	36	2026-02-01	475	1
13107	XXL	Forest Green	Plus Size	Slim	59	2026-03-25	475	1
13108	S	Charcoal Grey	Unisex	Slim	83	2026-02-23	476	13
13109	M	Charcoal Grey	Unisex	Slim	68	2026-03-06	476	13
13110	L	Charcoal Grey	Unisex	Slim	87	2026-03-16	476	13
13111	XL	Charcoal Grey	Unisex	Slim	97	2026-02-09	476	13
13112	S	White	Unisex	Slim	34	2026-03-02	476	13
13113	M	White	Unisex	Slim	89	2026-01-31	476	13
13114	L	White	Unisex	Slim	45	2026-02-20	476	13
13115	XL	White	Unisex	Slim	52	2026-03-13	476	13
13116	OS	Burgundy	One Size	One Size	21	2026-01-16	477	15
13117	OS	Forest Green	One Size	One Size	68	2026-03-03	477	15
13118	S	Navy Blue	Adults	Oversized	62	2026-03-08	478	4
13119	M	Navy Blue	Adults	Oversized	43	2026-02-23	478	4
13120	L	Navy Blue	Adults	Oversized	76	2026-02-02	478	4
13121	XL	Navy Blue	Adults	Oversized	81	2026-03-06	478	4
13122	S	Beige	Adults	Oversized	99	2026-02-19	478	4
13123	M	Beige	Adults	Oversized	51	2026-03-03	478	4
13124	L	Beige	Adults	Oversized	83	2026-01-07	478	4
13125	XL	Beige	Adults	Oversized	76	2026-01-12	478	4
13126	S	Forest Green	Maternity	Oversized	27	2026-01-10	479	3
13127	M	Forest Green	Maternity	Oversized	48	2026-02-07	479	3
13128	L	Forest Green	Maternity	Oversized	93	2026-01-28	479	3
13129	XL	Forest Green	Maternity	Oversized	88	2026-03-24	479	3
13130	S	Black	Maternity	Oversized	71	2026-02-20	479	3
13131	M	Black	Maternity	Oversized	100	2026-02-11	479	3
13132	L	Black	Maternity	Oversized	30	2026-02-17	479	3
13133	XL	Black	Maternity	Oversized	32	2026-02-07	479	3
13134	XXS	Charcoal Grey	Kids	Regular	25	2026-02-06	480	12
13135	XS	Charcoal Grey	Kids	Regular	25	2026-01-04	480	12
13136	S	Charcoal Grey	Kids	Regular	17	2026-01-26	480	12
13137	XXS	Forest Green	Kids	Regular	31	2026-01-16	480	12
13138	XS	Forest Green	Kids	Regular	42	2026-02-19	480	12
13139	S	Forest Green	Kids	Regular	38	2026-01-27	480	12
13140	OS	White	One Size	One Size	60	2026-03-21	481	15
13141	OS	Black	One Size	One Size	34	2026-02-27	481	15
13142	S	Charcoal Grey	Maternity	Oversized	25	2026-01-09	482	9
13143	M	Charcoal Grey	Maternity	Oversized	33	2026-01-13	482	9
13144	L	Charcoal Grey	Maternity	Oversized	69	2026-02-25	482	9
13145	XL	Charcoal Grey	Maternity	Oversized	40	2026-02-28	482	9
13146	S	Forest Green	Maternity	Oversized	17	2026-03-23	482	9
13147	M	Forest Green	Maternity	Oversized	15	2026-03-23	482	9
13148	L	Forest Green	Maternity	Oversized	42	2026-03-15	482	9
13149	XL	Forest Green	Maternity	Oversized	19	2026-01-01	482	9
13150	L	Royal Blue	Plus Size	Slim	71	2026-01-05	483	12
13151	XL	Royal Blue	Plus Size	Slim	63	2026-02-09	483	12
13152	XXL	Royal Blue	Plus Size	Slim	21	2026-03-01	483	12
13153	L	Navy Blue	Plus Size	Slim	52	2026-01-16	483	12
13154	XL	Navy Blue	Plus Size	Slim	19	2026-01-16	483	12
13155	XXL	Navy Blue	Plus Size	Slim	100	2026-02-12	483	12
13156	S	Navy Blue	Unisex	Regular	92	2026-02-16	484	12
13157	M	Navy Blue	Unisex	Regular	46	2026-03-23	484	12
13158	L	Navy Blue	Unisex	Regular	59	2026-02-04	484	12
13159	XL	Navy Blue	Unisex	Regular	94	2026-01-23	484	12
13160	S	Royal Blue	Unisex	Regular	53	2026-02-12	484	12
13161	M	Royal Blue	Unisex	Regular	52	2026-03-15	484	12
13162	L	Royal Blue	Unisex	Regular	60	2026-02-10	484	12
13163	XL	Royal Blue	Unisex	Regular	12	2026-03-23	484	12
13164	XXS	Navy Blue	Kids	Slim	57	2026-02-28	485	2
13165	XS	Navy Blue	Kids	Slim	23	2026-02-18	485	2
13166	S	Navy Blue	Kids	Slim	27	2026-03-25	485	2
13167	XXS	White	Kids	Slim	60	2026-03-13	485	2
13168	XS	White	Kids	Slim	67	2026-03-28	485	2
13169	S	White	Kids	Slim	27	2026-01-08	485	2
13170	S	Charcoal Grey	Adults	Slim	91	2026-03-26	486	7
13171	M	Charcoal Grey	Adults	Slim	98	2026-02-09	486	7
13172	L	Charcoal Grey	Adults	Slim	17	2026-01-24	486	7
13173	XL	Charcoal Grey	Adults	Slim	61	2026-02-03	486	7
13174	S	Burgundy	Adults	Slim	71	2026-01-03	486	7
13175	M	Burgundy	Adults	Slim	48	2026-01-07	486	7
13176	L	Burgundy	Adults	Slim	79	2026-02-06	486	7
13177	XL	Burgundy	Adults	Slim	68	2026-03-20	486	7
13178	L	Beige	Plus Size	Regular	80	2026-03-20	487	4
13179	XL	Beige	Plus Size	Regular	81	2026-03-13	487	4
13180	XXL	Beige	Plus Size	Regular	93	2026-03-28	487	4
13181	L	Navy Blue	Plus Size	Regular	88	2026-01-10	487	4
13182	XL	Navy Blue	Plus Size	Regular	17	2026-01-24	487	4
13183	XXL	Navy Blue	Plus Size	Regular	40	2026-01-22	487	4
13184	OS	Burgundy	One Size	One Size	52	2026-03-17	488	14
13185	OS	Beige	One Size	One Size	38	2026-03-19	488	14
13186	OS	Royal Blue	One Size	One Size	92	2026-02-09	489	14
13187	OS	Burgundy	One Size	One Size	75	2026-01-03	489	14
13188	S	White	Maternity	Slim	63	2026-03-12	490	7
13189	M	White	Maternity	Slim	37	2026-01-28	490	7
13190	L	White	Maternity	Slim	61	2026-02-25	490	7
13191	XL	White	Maternity	Slim	62	2026-01-06	490	7
13192	S	Black	Maternity	Slim	49	2026-03-16	490	7
13193	M	Black	Maternity	Slim	12	2026-03-06	490	7
13194	L	Black	Maternity	Slim	41	2026-01-26	490	7
13195	XL	Black	Maternity	Slim	55	2026-03-14	490	7
13196	S	Charcoal Grey	Unisex	Regular	34	2026-03-28	491	11
13197	M	Charcoal Grey	Unisex	Regular	100	2026-03-24	491	11
13198	L	Charcoal Grey	Unisex	Regular	71	2026-03-03	491	11
13199	XL	Charcoal Grey	Unisex	Regular	44	2026-02-17	491	11
13200	S	White	Unisex	Regular	71	2026-02-02	491	11
13201	M	White	Unisex	Regular	61	2026-01-26	491	11
13202	L	White	Unisex	Regular	27	2026-01-06	491	11
13203	XL	White	Unisex	Regular	37	2026-01-18	491	11
13204	S	Black	Unisex	Slim	80	2026-03-27	492	3
13205	M	Black	Unisex	Slim	33	2026-03-13	492	3
13206	L	Black	Unisex	Slim	39	2026-02-09	492	3
13207	XL	Black	Unisex	Slim	32	2026-01-16	492	3
13208	S	White	Unisex	Slim	65	2026-01-21	492	3
13209	M	White	Unisex	Slim	41	2026-01-14	492	3
13210	L	White	Unisex	Slim	67	2026-02-10	492	3
13211	XL	White	Unisex	Slim	62	2026-03-08	492	3
13212	XXS	Royal Blue	Kids	Regular	45	2026-01-27	493	12
13213	XS	Royal Blue	Kids	Regular	65	2026-01-29	493	12
13214	S	Royal Blue	Kids	Regular	15	2026-02-27	493	12
13215	XXS	Charcoal Grey	Kids	Regular	52	2026-02-26	493	12
13216	XS	Charcoal Grey	Kids	Regular	87	2026-01-09	493	12
13217	S	Charcoal Grey	Kids	Regular	51	2026-02-25	493	12
13218	L	Forest Green	Plus Size	Regular	72	2026-01-02	494	1
13219	XL	Forest Green	Plus Size	Regular	42	2026-01-22	494	1
13220	XXL	Forest Green	Plus Size	Regular	91	2026-01-31	494	1
13221	L	White	Plus Size	Regular	52	2026-01-27	494	1
13222	XL	White	Plus Size	Regular	88	2026-03-03	494	1
13223	XXL	White	Plus Size	Regular	82	2026-01-14	494	1
13224	L	Charcoal Grey	Plus Size	Oversized	96	2026-01-30	495	5
13225	XL	Charcoal Grey	Plus Size	Oversized	19	2026-02-14	495	5
13226	XXL	Charcoal Grey	Plus Size	Oversized	46	2026-01-25	495	5
13227	L	Black	Plus Size	Oversized	56	2026-01-05	495	5
13228	XL	Black	Plus Size	Oversized	49	2026-02-23	495	5
13229	XXL	Black	Plus Size	Oversized	10	2026-02-20	495	5
13230	16	White	Infants	Narrow Fit	48	2026-01-15	496	8
13231	17	White	Infants	Narrow Fit	31	2026-02-11	496	8
13232	18	White	Infants	Narrow Fit	68	2026-03-12	496	8
13233	19	White	Infants	Narrow Fit	83	2026-01-25	496	8
13234	20	White	Infants	Narrow Fit	23	2026-02-26	496	8
13235	16	Beige	Infants	Narrow Fit	93	2026-03-09	496	8
13236	17	Beige	Infants	Narrow Fit	23	2026-02-17	496	8
13237	18	Beige	Infants	Narrow Fit	39	2026-01-19	496	8
13238	19	Beige	Infants	Narrow Fit	89	2026-02-26	496	8
13239	20	Beige	Infants	Narrow Fit	30	2026-01-02	496	8
13240	XXS	Royal Blue	Kids	Regular	86	2026-02-17	497	11
13241	XS	Royal Blue	Kids	Regular	35	2026-01-26	497	11
13242	S	Royal Blue	Kids	Regular	26	2026-01-20	497	11
13243	XXS	White	Kids	Regular	63	2026-01-11	497	11
13244	XS	White	Kids	Regular	30	2026-03-01	497	11
13245	S	White	Kids	Regular	11	2026-02-22	497	11
13246	OS	Burgundy	One Size	One Size	94	2026-01-21	498	9
13247	OS	Forest Green	One Size	One Size	20	2026-03-19	498	9
13248	S	Forest Green	Maternity	Oversized	96	2026-02-02	499	2
13249	M	Forest Green	Maternity	Oversized	42	2026-03-04	499	2
13250	L	Forest Green	Maternity	Oversized	40	2026-01-29	499	2
13251	XL	Forest Green	Maternity	Oversized	45	2026-01-28	499	2
13252	S	Black	Maternity	Oversized	96	2026-01-06	499	2
13253	M	Black	Maternity	Oversized	30	2026-03-14	499	2
13254	L	Black	Maternity	Oversized	60	2026-01-30	499	2
13255	XL	Black	Maternity	Oversized	13	2026-01-12	499	2
13256	L	Burgundy	Plus Size	Oversized	34	2026-02-28	500	12
13257	XL	Burgundy	Plus Size	Oversized	42	2026-01-22	500	12
13258	XXL	Burgundy	Plus Size	Oversized	45	2026-03-10	500	12
13259	L	Charcoal Grey	Plus Size	Oversized	32	2026-01-15	500	12
13260	XL	Charcoal Grey	Plus Size	Oversized	51	2026-01-23	500	12
13261	XXL	Charcoal Grey	Plus Size	Oversized	47	2026-01-09	500	12
\.


--
-- TOC entry 5052 (class 0 OID 16557)
-- Dependencies: 221
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.products (p_id, p_name, p_brand, p_description, p_price, c_id) FROM stdin;
1	Organic Accessories	Levi s	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	275.76	9
2	Premium Sleepwear	Uniqlo	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	552.19	13
3	Urban T-Shirt	H&M	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	126.39	1
4	Vintage Socks	Gap	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	591.13	9
5	Urban Underwear	Uniqlo	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	846.99	7
6	Premium Knitwear	Prada	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	807.68	12
7	Classic Dress	Diesel	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	119.19	3
8	Premium Jeans	H&M	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	834.25	2
9	Slim-Fit Socks	Diesel	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	54.90	9
10	Slim-Fit Swimwear	Levi s	{"material": "Spandex", "season": "All-Season", "care": "Standard wash"}	360.31	6
11	Premium Skirt	Adidas	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	532.70	11
12	Organic Dress	Gap	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	733.29	3
13	Urban Dress	Nike	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	162.75	3
14	Classic Knitwear	Uniqlo	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	405.83	12
15	Classic Suit	Levi s	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	446.61	10
16	Urban Jeans	Levi s	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	281.78	2
17	Vintage Skirt	Adidas	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	784.83	11
18	Summer Skirt	H&M	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	620.89	11
19	Urban Accessories	Uniqlo	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	182.95	9
20	Urban Jeans	Levi s	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	272.16	2
21	Organic Coat	Gap	{"material": "Wool", "season": "Winter", "care": "Standard wash"}	296.56	4
22	Premium Socks	H&M	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	112.90	9
23	Oversized Sweater	Uniqlo	{"material": "Wool", "season": "All-Season", "care": "Standard wash"}	418.47	12
24	Oversized Swimwear	Nike	{"material": "Spandex", "season": "All-Season", "care": "Standard wash"}	428.32	6
25	Oversized Sleepwear	Adidas	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	736.94	13
26	Oversized Socks	Nike	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	592.14	9
27	Premium Sweater	Diesel	{"material": "Wool", "season": "Summer", "care": "Standard wash"}	515.99	12
28	Slim-Fit Bag	Uniqlo	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	646.96	14
29	Slim-Fit Jacket	Prada	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	542.04	4
30	Urban Sleepwear	Gucci	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	74.49	13
31	Urban Dress	Gucci	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	262.21	3
32	Sporty Skirt	H&M	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	614.67	11
33	Boho Swimwear	Prada	{"material": "Nylon", "season": "Winter", "care": "Standard wash"}	788.50	6
34	Oversized Jacket	Gucci	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	208.47	4
35	Classic Sweater	Nike	{"material": "Cashmere", "season": "All-Season", "care": "Standard wash"}	342.08	12
36	Oversized Skirt	Diesel	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	73.85	11
37	Premium Coat	Uniqlo	{"material": "Wool", "season": "Summer", "care": "Standard wash"}	383.42	4
38	Premium Jeans	Zara	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	547.65	2
39	Organic Suit	Prada	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	501.76	10
40	Vintage Activewear	Diesel	{"material": "Nylon", "season": "Winter", "care": "Standard wash"}	655.16	5
41	Slim-Fit Jeans	Prada	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	769.69	2
42	Summer Suit	H&M	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	78.21	10
43	Vintage Activewear	Adidas	{"material": "Nylon", "season": "All-Season", "care": "Standard wash"}	503.52	5
44	Summer Knitwear	Adidas	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	543.01	12
45	Boho T-Shirt	Levi s	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	455.22	1
46	Organic Jewelry	Gap	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	569.07	15
47	Vintage Socks	Prada	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	219.13	9
48	Oversized Swimwear	Prada	{"material": "Nylon", "season": "Winter", "care": "Standard wash"}	83.23	6
49	Organic Jewelry	Prada	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	499.37	15
50	Classic Swimwear	Nike	{"material": "Spandex", "season": "All-Season", "care": "Standard wash"}	355.55	6
51	Summer Swimwear	H&M	{"material": "Nylon", "season": "All-Season", "care": "Standard wash"}	146.19	6
52	Boho Activewear	Diesel	{"material": "Nylon", "season": "All-Season", "care": "Standard wash"}	673.20	5
53	Organic T-Shirt	Diesel	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	202.34	1
54	Vintage Jewelry	H&M	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	174.81	15
55	Urban Skirt	Zara	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	558.99	11
56	Premium Underwear	Levi s	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	471.72	7
57	Summer Dress	H&M	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	747.52	3
58	Summer Swimwear	Uniqlo	{"material": "Spandex", "season": "All-Season", "care": "Standard wash"}	819.35	6
59	Sporty Suit	Adidas	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	663.21	10
60	Boho Bag	Zara	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	281.01	14
61	Classic Coat	Prada	{"material": "Wool", "season": "Winter", "care": "Standard wash"}	604.07	4
62	Vintage Suit	Nike	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	72.96	10
63	Vintage Bag	H&M	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	698.58	14
64	Organic Bag	Gap	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	172.72	14
65	Urban Sweater	Diesel	{"material": "Cashmere", "season": "Summer", "care": "Standard wash"}	95.91	12
66	Oversized Socks	Diesel	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	55.92	9
67	Premium Bag	Levi s	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	201.93	14
68	Boho Sleepwear	Diesel	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	426.06	13
69	Slim-Fit Sleepwear	Gap	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	186.26	13
70	Classic Swimwear	Prada	{"material": "Spandex", "season": "Summer", "care": "Standard wash"}	819.92	6
71	Urban Skirt	Gucci	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	327.81	11
72	Boho Skirt	Adidas	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	207.77	11
73	Summer Skirt	H&M	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	362.39	11
74	Urban Jewelry	Levi s	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	609.53	15
75	Oversized Jacket	Zara	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	344.74	4
76	Organic Suit	Gap	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	112.54	10
77	Classic Coat	H&M	{"material": "Cashmere", "season": "Summer", "care": "Standard wash"}	349.75	4
78	Boho Suit	Zara	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	558.77	10
79	Sporty Bag	Diesel	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	504.84	14
80	Premium Underwear	Diesel	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	454.71	7
81	Summer Sleepwear	Diesel	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	837.50	13
82	Boho Socks	Prada	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	356.26	9
83	Classic Sweater	Uniqlo	{"material": "Cashmere", "season": "All-Season", "care": "Standard wash"}	820.70	12
84	Premium Bag	Gap	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	370.58	14
85	Vintage Suit	Prada	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	701.81	10
86	Oversized Sleepwear	Diesel	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	687.77	13
87	Urban Jewelry	Diesel	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	225.57	15
88	Sporty Accessories	Uniqlo	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	310.60	9
89	Boho Shoes	Zara	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	814.39	8
90	Organic Swimwear	Gap	{"material": "Spandex", "season": "All-Season", "care": "Standard wash"}	335.47	6
91	Oversized Accessories	Gap	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	64.48	9
92	Premium Jeans	Prada	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	447.18	2
93	Summer Sleepwear	Uniqlo	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	528.89	13
94	Summer Jewelry	Uniqlo	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	516.98	15
95	Classic Swimwear	Gucci	{"material": "Nylon", "season": "Summer", "care": "Standard wash"}	558.93	6
96	Sporty Sweater	Nike	{"material": "Wool", "season": "Winter", "care": "Standard wash"}	261.25	12
97	Classic Jewelry	Uniqlo	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	75.18	15
98	Classic Suit	Uniqlo	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	505.61	10
99	Urban Shoes	Adidas	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	503.83	8
100	Classic Shoes	H&M	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	699.82	8
101	Slim-Fit Accessories	Zara	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	368.85	9
102	Vintage Suit	Diesel	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	85.43	10
103	Urban Coat	Nike	{"material": "Wool", "season": "Summer", "care": "Standard wash"}	178.18	4
104	Urban Jacket	Uniqlo	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	296.19	4
105	Classic Activewear	Prada	{"material": "Nylon", "season": "Winter", "care": "Standard wash"}	597.74	5
106	Classic Knitwear	Gucci	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	735.91	12
107	Premium Sleepwear	Gap	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	617.24	13
108	Sporty Sleepwear	Levi s	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	598.68	13
109	Sporty Jeans	Gap	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	753.91	2
110	Slim-Fit Jewelry	Uniqlo	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	730.32	15
111	Oversized Swimwear	Diesel	{"material": "Nylon", "season": "All-Season", "care": "Standard wash"}	282.73	6
112	Sporty Swimwear	Zara	{"material": "Spandex", "season": "All-Season", "care": "Standard wash"}	745.25	6
113	Oversized Sweater	Gap	{"material": "Wool", "season": "Summer", "care": "Standard wash"}	189.89	12
114	Classic Accessories	Uniqlo	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	375.18	9
115	Classic Jewelry	Prada	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	642.28	15
116	Oversized Accessories	Zara	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	230.55	9
117	Boho T-Shirt	Uniqlo	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	325.10	1
118	Sporty Suit	Adidas	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	158.35	10
119	Boho Bag	H&M	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	433.39	14
120	Sporty Jewelry	Uniqlo	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	649.93	15
121	Boho Suit	Gucci	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	474.95	10
122	Premium Knitwear	Levi s	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	647.71	12
123	Slim-Fit Underwear	Uniqlo	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	344.31	7
124	Premium Skirt	Gap	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	497.36	11
125	Classic Underwear	H&M	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	355.82	7
126	Sporty T-Shirt	Prada	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	421.79	1
127	Sporty Sweater	Prada	{"material": "Cashmere", "season": "Summer", "care": "Standard wash"}	76.08	12
128	Boho Jacket	Gap	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	427.48	4
129	Urban Activewear	Adidas	{"material": "Spandex", "season": "All-Season", "care": "Standard wash"}	475.94	5
130	Summer Knitwear	Gucci	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	782.47	12
131	Boho Sleepwear	Zara	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	742.34	13
132	Boho Suit	Levi s	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	109.78	10
133	Sporty Coat	Adidas	{"material": "Wool", "season": "Summer", "care": "Standard wash"}	32.33	4
134	Summer Skirt	Zara	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	165.15	11
135	Boho Suit	H&M	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	520.51	10
136	Vintage Accessories	Diesel	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	470.81	9
137	Premium Knitwear	H&M	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	311.19	12
138	Classic Jeans	Gap	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	598.06	2
139	Premium Jeans	Zara	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	124.38	2
140	Classic Jacket	Diesel	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	843.28	4
141	Vintage Jeans	Prada	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	398.07	2
142	Classic Suit	Levi s	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	158.73	10
143	Sporty Jacket	Prada	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	279.91	4
144	Boho Accessories	Gap	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	138.66	9
145	Premium Suit	Prada	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	180.31	10
146	Classic Accessories	Uniqlo	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	41.26	9
147	Premium Suit	Gap	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	138.55	10
148	Vintage Jewelry	Gucci	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	673.77	15
149	Sporty Jacket	Levi s	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	708.72	4
150	Organic Swimwear	Gucci	{"material": "Spandex", "season": "Summer", "care": "Standard wash"}	652.16	6
151	Classic Sleepwear	H&M	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	445.46	13
152	Oversized Jewelry	Nike	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	720.42	15
153	Summer Suit	Gucci	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	453.40	10
154	Organic Underwear	Adidas	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	219.52	7
155	Classic Jeans	Uniqlo	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	176.79	2
156	Organic Socks	Prada	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	325.09	9
157	Slim-Fit Shoes	Diesel	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	522.83	8
158	Premium Jewelry	Adidas	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	559.70	15
159	Boho Bag	Prada	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	394.65	14
160	Boho Shoes	Zara	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	447.53	8
161	Sporty Coat	Levi s	{"material": "Wool", "season": "Winter", "care": "Standard wash"}	743.90	4
162	Oversized Jewelry	Nike	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	86.81	15
163	Urban Jeans	Nike	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	67.72	2
164	Vintage T-Shirt	Gucci	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	146.94	1
165	Vintage Sleepwear	Diesel	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	217.34	13
166	Oversized Activewear	Diesel	{"material": "Spandex", "season": "All-Season", "care": "Standard wash"}	371.61	5
167	Vintage Sleepwear	H&M	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	383.75	13
168	Urban Shoes	Nike	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	80.18	8
169	Organic Coat	Gucci	{"material": "Cashmere", "season": "Winter", "care": "Standard wash"}	311.04	4
170	Sporty Dress	H&M	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	720.89	3
171	Sporty Socks	Gucci	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	603.72	9
172	Urban Socks	Zara	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	408.37	9
173	Premium Sleepwear	Levi s	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	830.52	13
174	Vintage Socks	Levi s	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	771.15	9
175	Slim-Fit Underwear	Adidas	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	25.02	7
176	Summer Sleepwear	H&M	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	701.55	13
177	Oversized Jewelry	Prada	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	332.54	15
178	Slim-Fit Shoes	Uniqlo	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	257.13	8
179	Vintage Underwear	Prada	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	589.92	7
180	Urban Swimwear	H&M	{"material": "Nylon", "season": "All-Season", "care": "Standard wash"}	609.33	6
181	Boho Sweater	Diesel	{"material": "Cashmere", "season": "Summer", "care": "Standard wash"}	685.73	12
182	Vintage Jewelry	Prada	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	543.35	15
183	Boho Swimwear	Gap	{"material": "Spandex", "season": "All-Season", "care": "Standard wash"}	487.16	6
184	Classic Jacket	Adidas	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	754.00	4
185	Boho Sweater	Gucci	{"material": "Wool", "season": "All-Season", "care": "Standard wash"}	27.84	12
186	Urban Suit	Nike	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	810.53	10
187	Summer T-Shirt	Gucci	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	97.98	1
188	Classic Activewear	Gap	{"material": "Spandex", "season": "Summer", "care": "Standard wash"}	355.15	5
189	Classic Activewear	Adidas	{"material": "Spandex", "season": "All-Season", "care": "Standard wash"}	692.51	5
190	Premium Jeans	H&M	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	464.28	2
191	Boho Jacket	Adidas	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	273.67	4
192	Organic Sleepwear	Levi s	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	426.17	13
193	Classic Suit	Gucci	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	490.73	10
194	Slim-Fit Jewelry	Gucci	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	252.99	15
195	Summer Knitwear	Gap	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	830.35	12
196	Urban Sleepwear	Gucci	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	28.44	13
197	Vintage Underwear	Gap	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	770.30	7
198	Boho Bag	Nike	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	793.17	14
199	Vintage Accessories	Adidas	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	145.67	9
200	Summer Underwear	Adidas	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	143.68	7
201	Premium T-Shirt	Nike	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	474.39	1
202	Boho Skirt	Uniqlo	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	732.40	11
203	Urban Socks	Uniqlo	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	789.24	9
204	Slim-Fit Bag	Prada	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	431.74	14
205	Boho Jewelry	Gap	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	482.87	15
206	Premium Skirt	Gap	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	123.25	11
207	Sporty Jewelry	Gucci	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	76.94	15
208	Vintage Bag	Levi s	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	79.71	14
209	Boho Socks	Gucci	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	668.84	9
210	Premium Dress	Diesel	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	606.19	3
211	Premium Dress	Nike	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	335.45	3
212	Organic Swimwear	Diesel	{"material": "Spandex", "season": "All-Season", "care": "Standard wash"}	787.66	6
213	Boho Jeans	Uniqlo	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	526.05	2
214	Summer Shoes	Prada	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	657.25	8
215	Summer Suit	H&M	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	384.15	10
216	Organic T-Shirt	Prada	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	289.14	1
217	Premium Activewear	Adidas	{"material": "Spandex", "season": "Winter", "care": "Standard wash"}	661.39	5
218	Summer Jacket	Gucci	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	106.28	4
219	Sporty Skirt	Prada	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	349.77	11
220	Slim-Fit Jacket	Uniqlo	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	619.03	4
221	Premium Suit	Adidas	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	580.25	10
222	Urban T-Shirt	Gap	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	177.97	1
223	Sporty Coat	Diesel	{"material": "Wool", "season": "Winter", "care": "Standard wash"}	160.83	4
224	Classic Accessories	Nike	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	565.64	9
225	Urban Knitwear	Gap	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	59.86	12
226	Organic Accessories	Adidas	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	566.42	9
227	Vintage T-Shirt	Prada	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	583.56	1
228	Summer Swimwear	Uniqlo	{"material": "Spandex", "season": "All-Season", "care": "Standard wash"}	808.84	6
229	Organic T-Shirt	Nike	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	173.30	1
230	Oversized Skirt	Zara	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	786.40	11
231	Boho Activewear	Prada	{"material": "Nylon", "season": "Winter", "care": "Standard wash"}	793.97	5
232	Urban Coat	Zara	{"material": "Wool", "season": "Summer", "care": "Standard wash"}	356.95	4
233	Slim-Fit Dress	Levi s	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	421.78	3
234	Boho Underwear	H&M	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	43.13	7
235	Classic Coat	Prada	{"material": "Cashmere", "season": "Winter", "care": "Standard wash"}	131.49	4
236	Vintage Underwear	Gap	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	170.73	7
237	Boho Shoes	Nike	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	827.53	8
238	Summer Skirt	Nike	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	812.16	11
239	Urban Socks	Nike	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	696.21	9
240	Boho Knitwear	Gucci	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	120.26	12
241	Classic Jacket	Zara	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	797.18	4
242	Classic Suit	Gucci	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	413.64	10
243	Organic Suit	H&M	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	107.56	10
244	Classic Sleepwear	H&M	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	487.25	13
245	Urban Sleepwear	Uniqlo	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	184.58	13
246	Boho Coat	Prada	{"material": "Cashmere", "season": "Winter", "care": "Standard wash"}	340.04	4
247	Slim-Fit Jewelry	Nike	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	509.64	15
248	Classic Jewelry	Uniqlo	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	156.69	15
249	Premium Suit	Uniqlo	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	103.42	10
250	Organic Jeans	Gap	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	358.48	2
251	Sporty Accessories	Nike	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	132.96	9
252	Slim-Fit Underwear	Diesel	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	746.48	7
253	Slim-Fit Jewelry	Gap	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	333.32	15
254	Oversized Dress	H&M	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	660.86	3
255	Summer Suit	Levi s	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	218.11	10
256	Vintage Jacket	Adidas	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	415.06	4
257	Slim-Fit Jewelry	Zara	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	310.41	15
258	Vintage Jewelry	Diesel	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	259.30	15
259	Slim-Fit Coat	Prada	{"material": "Cashmere", "season": "All-Season", "care": "Standard wash"}	536.71	4
260	Boho Jewelry	Prada	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	713.36	15
261	Vintage Swimwear	Uniqlo	{"material": "Nylon", "season": "All-Season", "care": "Standard wash"}	831.37	6
262	Slim-Fit Underwear	H&M	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	595.09	7
263	Premium Coat	H&M	{"material": "Wool", "season": "Winter", "care": "Standard wash"}	412.95	4
264	Slim-Fit Jeans	Prada	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	700.88	2
265	Slim-Fit Activewear	Prada	{"material": "Spandex", "season": "Summer", "care": "Standard wash"}	213.46	5
266	Urban Sweater	Gucci	{"material": "Cashmere", "season": "All-Season", "care": "Standard wash"}	33.21	12
267	Sporty Knitwear	Prada	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	478.89	12
268	Oversized T-Shirt	Gucci	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	396.77	1
269	Classic Suit	Levi s	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	467.03	10
270	Urban Bag	Adidas	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	718.34	14
271	Sporty Swimwear	Zara	{"material": "Nylon", "season": "Summer", "care": "Standard wash"}	57.38	6
272	Slim-Fit Activewear	Prada	{"material": "Nylon", "season": "Winter", "care": "Standard wash"}	595.47	5
273	Classic Jacket	H&M	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	250.73	4
274	Urban Sweater	Gap	{"material": "Wool", "season": "Winter", "care": "Standard wash"}	69.06	12
275	Urban Knitwear	Diesel	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	173.52	12
276	Oversized Accessories	Prada	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	580.36	9
277	Organic Shoes	Gucci	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	227.27	8
278	Premium Dress	Prada	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	833.30	3
279	Slim-Fit Jewelry	Gap	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	633.54	15
280	Vintage Skirt	Nike	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	60.11	11
281	Premium Knitwear	Gap	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	678.71	12
282	Organic Knitwear	Gucci	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	731.74	12
283	Sporty T-Shirt	H&M	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	721.05	1
284	Boho Jacket	Uniqlo	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	624.42	4
285	Oversized Activewear	Nike	{"material": "Nylon", "season": "Summer", "care": "Standard wash"}	311.86	5
286	Vintage Bag	Uniqlo	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	569.37	14
287	Sporty Shoes	Zara	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	343.18	8
288	Boho Jacket	Gap	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	615.90	4
289	Slim-Fit Swimwear	Zara	{"material": "Spandex", "season": "Summer", "care": "Standard wash"}	653.91	6
290	Boho Jacket	Prada	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	29.84	4
291	Slim-Fit Activewear	Gucci	{"material": "Spandex", "season": "Winter", "care": "Standard wash"}	484.87	5
292	Sporty Sweater	Gucci	{"material": "Cashmere", "season": "Summer", "care": "Standard wash"}	192.06	12
293	Urban Accessories	Gap	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	213.39	9
294	Urban Jeans	Levi s	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	807.66	2
295	Sporty Bag	H&M	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	533.66	14
296	Boho T-Shirt	Uniqlo	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	39.83	1
297	Oversized Jacket	Zara	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	142.11	4
298	Oversized Shoes	H&M	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	413.03	8
299	Premium Accessories	Adidas	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	27.50	9
300	Sporty Coat	Levi s	{"material": "Cashmere", "season": "All-Season", "care": "Standard wash"}	217.55	4
301	Oversized Sweater	Adidas	{"material": "Cashmere", "season": "Summer", "care": "Standard wash"}	20.33	12
302	Oversized Swimwear	H&M	{"material": "Spandex", "season": "All-Season", "care": "Standard wash"}	23.35	6
303	Premium Jacket	Zara	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	543.70	4
304	Premium Accessories	Zara	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	426.67	9
305	Slim-Fit Swimwear	Diesel	{"material": "Spandex", "season": "All-Season", "care": "Standard wash"}	141.61	6
306	Oversized T-Shirt	Diesel	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	762.05	1
307	Organic Socks	Zara	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	402.75	9
308	Organic Jacket	Gap	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	580.79	4
309	Oversized Coat	Diesel	{"material": "Wool", "season": "Winter", "care": "Standard wash"}	826.00	4
310	Premium Dress	Zara	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	729.78	3
311	Summer Sweater	Nike	{"material": "Wool", "season": "All-Season", "care": "Standard wash"}	192.41	12
312	Oversized Suit	Zara	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	801.68	10
313	Organic Shoes	Levi s	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	108.13	8
314	Oversized Swimwear	Adidas	{"material": "Nylon", "season": "Winter", "care": "Standard wash"}	841.41	6
315	Oversized Skirt	Zara	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	810.42	11
316	Urban Socks	Nike	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	708.86	9
317	Vintage Suit	Prada	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	782.99	10
318	Sporty Accessories	Prada	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	222.81	9
319	Premium Activewear	Diesel	{"material": "Spandex", "season": "Summer", "care": "Standard wash"}	261.03	5
320	Premium Bag	Uniqlo	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	542.52	14
321	Vintage Suit	Prada	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	672.92	10
322	Slim-Fit Swimwear	Nike	{"material": "Nylon", "season": "Summer", "care": "Standard wash"}	843.11	6
323	Boho Skirt	Prada	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	847.25	11
324	Sporty Jeans	Nike	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	78.72	2
325	Slim-Fit Coat	Prada	{"material": "Wool", "season": "Summer", "care": "Standard wash"}	202.45	4
326	Sporty Underwear	Diesel	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	367.27	7
327	Organic Coat	H&M	{"material": "Wool", "season": "Summer", "care": "Standard wash"}	588.10	4
328	Vintage Underwear	Adidas	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	832.07	7
329	Slim-Fit Sweater	Uniqlo	{"material": "Cashmere", "season": "All-Season", "care": "Standard wash"}	53.90	12
330	Sporty Sweater	Diesel	{"material": "Cashmere", "season": "All-Season", "care": "Standard wash"}	784.87	12
331	Oversized Knitwear	Diesel	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	425.68	12
332	Urban Jeans	Adidas	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	658.08	2
333	Summer Shoes	H&M	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	543.53	8
334	Organic Underwear	Levi s	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	701.27	7
335	Vintage Dress	H&M	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	503.80	3
336	Premium Sweater	Zara	{"material": "Cashmere", "season": "Summer", "care": "Standard wash"}	539.39	12
337	Slim-Fit Activewear	Nike	{"material": "Spandex", "season": "All-Season", "care": "Standard wash"}	369.20	5
338	Boho Shoes	H&M	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	211.96	8
339	Oversized Jeans	Levi s	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	114.35	2
340	Organic Sweater	Zara	{"material": "Wool", "season": "Summer", "care": "Standard wash"}	583.95	12
341	Sporty Jeans	Gap	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	354.66	2
342	Boho Underwear	Adidas	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	508.11	7
343	Boho Jeans	Levi s	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	37.38	2
344	Summer Jewelry	Zara	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	133.30	15
345	Urban Swimwear	Zara	{"material": "Nylon", "season": "Winter", "care": "Standard wash"}	190.55	6
346	Oversized Sleepwear	Nike	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	659.15	13
347	Premium Swimwear	Adidas	{"material": "Spandex", "season": "Winter", "care": "Standard wash"}	711.06	6
348	Sporty Accessories	Gucci	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	150.25	9
349	Sporty Jacket	Uniqlo	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	797.39	4
350	Summer Sleepwear	Adidas	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	506.00	13
351	Oversized Jeans	Nike	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	557.59	2
352	Vintage Shoes	Levi s	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	424.34	8
353	Urban Knitwear	Zara	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	467.47	12
354	Slim-Fit Skirt	Levi s	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	454.09	11
355	Oversized Suit	Nike	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	800.53	10
356	Organic Dress	Nike	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	150.23	3
357	Organic Shoes	Diesel	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	687.08	8
358	Oversized Swimwear	Diesel	{"material": "Nylon", "season": "Summer", "care": "Standard wash"}	523.31	6
359	Vintage Jeans	Adidas	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	389.62	2
360	Urban Accessories	Nike	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	625.01	9
361	Organic Knitwear	Prada	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	373.58	12
362	Organic Underwear	Adidas	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	809.72	7
363	Slim-Fit T-Shirt	Diesel	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	130.72	1
364	Premium Knitwear	Gap	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	813.78	12
365	Urban Dress	Gucci	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	779.53	3
366	Slim-Fit Socks	Gucci	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	745.76	9
367	Oversized Activewear	Prada	{"material": "Nylon", "season": "Summer", "care": "Standard wash"}	76.19	5
368	Slim-Fit Socks	Gap	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	62.54	9
369	Sporty Sleepwear	H&M	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	180.91	13
370	Organic Activewear	Zara	{"material": "Nylon", "season": "Summer", "care": "Standard wash"}	845.87	5
371	Urban Swimwear	Uniqlo	{"material": "Nylon", "season": "Summer", "care": "Standard wash"}	358.06	6
372	Urban Coat	H&M	{"material": "Cashmere", "season": "All-Season", "care": "Standard wash"}	32.62	4
373	Vintage Accessories	H&M	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	586.98	9
374	Classic Skirt	Gucci	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	412.62	11
375	Urban Socks	Uniqlo	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	710.61	9
376	Slim-Fit Coat	Prada	{"material": "Wool", "season": "Summer", "care": "Standard wash"}	192.70	4
377	Premium Sweater	Zara	{"material": "Wool", "season": "All-Season", "care": "Standard wash"}	549.58	12
378	Slim-Fit Knitwear	H&M	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	714.70	12
379	Sporty Coat	Gap	{"material": "Cashmere", "season": "All-Season", "care": "Standard wash"}	730.58	4
380	Premium Socks	Nike	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	626.76	9
381	Oversized Sweater	Gucci	{"material": "Cashmere", "season": "Winter", "care": "Standard wash"}	549.77	12
382	Boho Socks	Adidas	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	180.20	9
383	Urban Skirt	Nike	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	422.16	11
384	Premium Coat	Uniqlo	{"material": "Wool", "season": "All-Season", "care": "Standard wash"}	213.25	4
385	Vintage T-Shirt	Levi s	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	299.39	1
386	Summer Accessories	Prada	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	26.78	9
387	Urban Skirt	Levi s	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	161.08	11
388	Sporty Jeans	Nike	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	76.59	2
389	Boho Socks	Zara	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	92.07	9
390	Premium Skirt	Nike	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	290.19	11
391	Vintage Dress	Adidas	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	435.80	3
392	Urban Underwear	Prada	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	151.67	7
393	Sporty Underwear	Uniqlo	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	777.13	7
394	Urban Coat	Levi s	{"material": "Cashmere", "season": "Winter", "care": "Standard wash"}	63.26	4
395	Vintage Dress	Levi s	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	762.68	3
396	Classic Suit	Gucci	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	161.51	10
397	Oversized Bag	H&M	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	98.81	14
398	Vintage Underwear	Adidas	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	738.65	7
399	Urban Sleepwear	Adidas	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	121.12	13
400	Organic Socks	H&M	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	170.79	9
401	Urban Sleepwear	Gap	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	569.54	13
402	Slim-Fit Underwear	Gucci	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	194.72	7
403	Organic Bag	Adidas	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	315.89	14
404	Classic Knitwear	Nike	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	620.68	12
405	Boho Activewear	H&M	{"material": "Spandex", "season": "All-Season", "care": "Standard wash"}	91.87	5
406	Premium Sweater	Levi s	{"material": "Cashmere", "season": "All-Season", "care": "Standard wash"}	182.45	12
407	Urban Suit	Adidas	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	370.15	10
408	Boho Knitwear	Levi s	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	766.90	12
409	Classic Sleepwear	Nike	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	561.95	13
410	Vintage Jeans	Levi s	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	435.79	2
411	Sporty Jacket	Uniqlo	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	298.93	4
412	Vintage Sweater	Zara	{"material": "Wool", "season": "All-Season", "care": "Standard wash"}	601.70	12
413	Sporty Jeans	Gucci	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	76.24	2
414	Urban T-Shirt	Gap	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	385.34	1
415	Classic Activewear	Levi s	{"material": "Nylon", "season": "Winter", "care": "Standard wash"}	590.63	5
416	Sporty Skirt	Gucci	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	768.88	11
417	Vintage Shoes	Gucci	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	194.17	8
418	Classic T-Shirt	Adidas	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	629.01	1
419	Oversized Dress	Nike	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	408.01	3
420	Oversized T-Shirt	Uniqlo	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	24.33	1
421	Slim-Fit Dress	Uniqlo	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	661.50	3
422	Sporty Coat	Prada	{"material": "Cashmere", "season": "Winter", "care": "Standard wash"}	708.72	4
423	Organic Knitwear	Uniqlo	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	696.16	12
424	Summer Sleepwear	Gucci	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	724.69	13
425	Premium Dress	H&M	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	57.41	3
426	Premium Jewelry	Uniqlo	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	785.81	15
427	Boho Jacket	H&M	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	773.50	4
428	Vintage Dress	Prada	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	807.34	3
429	Organic Coat	Adidas	{"material": "Wool", "season": "Summer", "care": "Standard wash"}	88.99	4
430	Vintage Coat	Zara	{"material": "Cashmere", "season": "All-Season", "care": "Standard wash"}	299.13	4
431	Boho Accessories	Diesel	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	778.34	9
432	Summer Jeans	Diesel	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	825.65	2
433	Urban Knitwear	Zara	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	205.46	12
434	Organic Accessories	Uniqlo	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	687.37	9
435	Sporty Activewear	Nike	{"material": "Nylon", "season": "All-Season", "care": "Standard wash"}	79.78	5
436	Summer Activewear	Uniqlo	{"material": "Spandex", "season": "Summer", "care": "Standard wash"}	708.71	5
437	Slim-Fit Jewelry	Gap	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	66.18	15
438	Slim-Fit Activewear	Diesel	{"material": "Nylon", "season": "All-Season", "care": "Standard wash"}	331.26	5
439	Sporty Skirt	Levi s	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	37.38	11
440	Sporty Activewear	Prada	{"material": "Nylon", "season": "All-Season", "care": "Standard wash"}	176.00	5
441	Summer Suit	Zara	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	116.33	10
442	Organic Sweater	Adidas	{"material": "Cashmere", "season": "Winter", "care": "Standard wash"}	490.03	12
443	Classic Knitwear	Levi s	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	259.97	12
444	Summer Sweater	Nike	{"material": "Cashmere", "season": "Summer", "care": "Standard wash"}	578.23	12
445	Summer Coat	Gucci	{"material": "Wool", "season": "Summer", "care": "Standard wash"}	427.98	4
446	Slim-Fit Coat	Gap	{"material": "Wool", "season": "Winter", "care": "Standard wash"}	414.43	4
447	Oversized Jacket	Prada	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	337.84	4
448	Boho Skirt	Zara	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	222.66	11
449	Sporty Jacket	Levi s	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	587.43	4
450	Sporty Sweater	Uniqlo	{"material": "Cashmere", "season": "All-Season", "care": "Standard wash"}	221.90	12
451	Urban Jeans	Nike	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	460.75	2
452	Boho Sleepwear	Nike	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	204.16	13
453	Urban Jeans	Diesel	{"material": "Cotton", "season": "Winter", "care": "Standard wash"}	577.52	2
454	Boho Skirt	Prada	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	330.72	11
455	Premium Sleepwear	Levi s	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	526.36	13
456	Classic Suit	Diesel	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	499.13	10
457	Sporty Dress	H&M	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	615.84	3
458	Organic Suit	H&M	{"material": "Linen", "season": "Summer", "care": "Standard wash"}	505.22	10
459	Boho Activewear	Adidas	{"material": "Spandex", "season": "Winter", "care": "Standard wash"}	26.75	5
460	Boho Jeans	Diesel	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	664.06	2
461	Urban Shoes	Uniqlo	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	26.39	8
462	Summer Sleepwear	Zara	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	428.52	13
463	Summer Underwear	Gucci	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	127.51	7
464	Vintage Dress	Gap	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	425.37	3
465	Oversized Jeans	H&M	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	51.41	2
466	Summer Knitwear	Uniqlo	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	726.84	12
467	Oversized Socks	Levi s	{"material": "Linen", "season": "All-Season", "care": "Standard wash"}	218.80	9
468	Summer Dress	Levi s	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	126.93	3
469	Summer Jacket	H&M	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	738.56	4
470	Sporty Swimwear	H&M	{"material": "Spandex", "season": "Winter", "care": "Standard wash"}	392.27	6
471	Summer Coat	Nike	{"material": "Cashmere", "season": "Summer", "care": "Standard wash"}	536.11	4
472	Classic Suit	Gucci	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	206.57	10
473	Premium Shoes	Diesel	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	788.69	8
474	Summer Knitwear	H&M	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	754.04	12
475	Slim-Fit T-Shirt	H&M	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	680.47	1
476	Urban Sleepwear	Levi s	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	52.73	13
477	Urban Jewelry	H&M	{"material": "Denim", "season": "Winter", "care": "Standard wash"}	597.29	15
478	Summer Jacket	Prada	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	24.13	4
479	Organic Dress	Prada	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	696.61	3
480	Summer Knitwear	Zara	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	99.82	12
481	Premium Jewelry	Uniqlo	{"material": "Cotton", "season": "Summer", "care": "Standard wash"}	29.62	15
482	Oversized Socks	Diesel	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	317.88	9
483	Classic Knitwear	H&M	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	214.18	12
484	Premium Sweater	Prada	{"material": "Cashmere", "season": "Winter", "care": "Standard wash"}	37.22	12
485	Oversized Jeans	Adidas	{"material": "Silk", "season": "All-Season", "care": "Standard wash"}	169.72	2
486	Organic Underwear	Prada	{"material": "Denim", "season": "All-Season", "care": "Standard wash"}	438.22	7
487	Sporty Coat	H&M	{"material": "Wool", "season": "Winter", "care": "Standard wash"}	284.73	4
488	Classic Bag	Levi s	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	459.37	14
489	Premium Bag	Zara	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	788.47	14
490	Summer Underwear	Levi s	{"material": "Linen", "season": "Winter", "care": "Standard wash"}	714.36	7
491	Sporty Skirt	Levi s	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	412.83	11
492	Urban Dress	Zara	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	358.36	3
493	Boho Sweater	Diesel	{"material": "Wool", "season": "Summer", "care": "Standard wash"}	612.92	12
494	Slim-Fit T-Shirt	Zara	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	325.66	1
495	Slim-Fit Activewear	Diesel	{"material": "Spandex", "season": "All-Season", "care": "Standard wash"}	195.30	5
496	Organic Shoes	Prada	{"material": "Denim", "season": "Summer", "care": "Standard wash"}	89.11	8
497	Vintage Skirt	Gap	{"material": "Silk", "season": "Winter", "care": "Standard wash"}	57.03	11
498	Slim-Fit Accessories	Levi s	{"material": "Cotton", "season": "All-Season", "care": "Standard wash"}	77.18	9
499	Vintage Jeans	Uniqlo	{"material": "Silk", "season": "Summer", "care": "Standard wash"}	35.00	2
500	Premium Sweater	Gucci	{"material": "Wool", "season": "Winter", "care": "Standard wash"}	766.47	12
\.


--
-- TOC entry 5055 (class 0 OID 16593)
-- Dependencies: 224
-- Data for Name: stock_orders; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.stock_orders (order_id, order_date, order_status, expected_delivery, s_id, total_amount, total_items_count) FROM stdin;
1	2026-03-02	Delivered	2026-03-12	63364	55864.18	312
2	2025-11-05	Delivered	2025-11-13	64169	57752.23	366
3	2025-11-18	Pending	2025-11-30	19800	42982.93	188
4	2025-12-06	Shipped	2025-12-08	28549	84147.39	442
5	2025-11-24	Delivered	2025-12-06	41304	38815.73	158
6	2025-10-21	Delivered	2025-10-28	28566	62609.32	222
7	2026-02-10	Delivered	2026-02-19	80093	89646.96	396
8	2025-11-03	Delivered	2025-11-06	76308	58349.06	182
9	2025-10-11	Delivered	2025-10-17	97641	79145.48	496
10	2026-03-04	Delivered	2026-03-15	91992	63720.50	452
11	2026-01-23	Delivered	2026-01-26	77008	91713.16	350
12	2026-03-15	Pending	2026-03-17	70279	50237.35	256
13	2025-12-24	Delivered	2026-01-03	64169	49945.05	402
14	2025-12-09	Delivered	2025-12-19	22398	56976.30	212
15	2026-01-05	Delivered	2026-01-11	56622	50849.69	398
16	2026-03-08	Shipped	2026-03-18	67749	107726.80	344
17	2026-02-13	Delivered	2026-02-22	80534	56350.67	346
18	2025-10-09	Shipped	2025-10-15	64169	60611.85	382
19	2025-11-19	Delivered	2025-11-25	76308	121633.33	370
20	2026-01-02	Delivered	2026-01-14	45992	41457.07	282
21	2025-11-10	Delivered	2025-11-20	19800	49857.94	184
22	2026-02-12	Delivered	2026-02-24	28179	62161.68	232
23	2025-10-29	Pending	2025-11-10	15044	43013.01	162
24	2026-03-02	Delivered	2026-03-04	81877	67190.22	308
25	2026-01-04	Delivered	2026-01-07	77699	54535.82	224
26	2025-10-02	Delivered	2025-10-05	15044	32687.20	148
27	2026-01-31	Delivered	2026-02-07	80534	43098.81	264
28	2025-12-09	Delivered	2025-12-16	63364	47647.34	254
29	2026-01-24	Delivered	2026-01-28	80093	76226.18	306
30	2026-01-10	Delivered	2026-01-17	13688	74409.86	244
31	2026-03-10	Delivered	2026-03-18	15044	41725.91	162
32	2026-02-11	Delivered	2026-02-17	28179	69266.48	222
33	2025-10-02	Delivered	2025-10-13	21136	163305.71	446
34	2025-12-27	Delivered	2026-01-06	38189	74064.67	306
35	2025-12-16	Shipped	2025-12-24	81518	44022.88	182
36	2025-12-20	Shipped	2025-12-25	81877	64609.57	336
37	2026-01-09	Delivered	2026-01-19	77699	74972.18	288
38	2025-11-27	Delivered	2025-12-08	93377	106256.81	312
39	2025-10-05	Delivered	2025-10-11	29919	79032.58	230
40	2025-11-06	Delivered	2025-11-12	28741	37562.16	136
41	2025-10-25	Delivered	2025-11-04	55508	61256.69	314
42	2026-03-03	Delivered	2026-03-05	31386	66261.23	234
43	2025-12-17	Delivered	2025-12-29	55508	54171.15	294
44	2025-10-30	Delivered	2025-11-02	21136	76505.23	234
45	2026-01-17	Delivered	2026-01-21	28566	37893.87	144
46	2026-01-08	Delivered	2026-01-15	73557	75128.10	242
47	2025-11-23	Delivered	2025-11-29	31386	54999.06	210
48	2026-01-22	Delivered	2026-01-28	50779	171564.15	468
49	2025-11-15	Shipped	2025-11-24	80534	60141.52	328
50	2025-12-27	Delivered	2025-12-31	28179	59436.33	228
51	2025-11-09	Delivered	2025-11-14	84386	45145.19	230
52	2025-11-17	Delivered	2025-11-28	82996	59185.14	372
53	2026-03-15	Delivered	2026-03-21	77008	97338.65	396
54	2025-12-17	Delivered	2025-12-19	81877	67732.55	356
55	2025-10-26	Delivered	2025-10-29	73557	53363.04	164
56	2025-12-12	Pending	2025-12-14	70279	62588.07	354
57	2025-11-14	Delivered	2025-11-21	45992	76980.86	504
58	2026-03-21	Delivered	2026-03-23	33455	107634.63	426
59	2026-01-11	Delivered	2026-01-21	73557	62900.71	252
60	2026-03-24	Pending	2026-04-05	28741	52815.48	198
61	2026-02-26	Delivered	2026-03-04	67749	111670.79	342
62	2026-01-30	Delivered	2026-02-04	19800	51963.48	226
63	2025-11-16	Delivered	2025-11-22	93377	64290.84	216
64	2026-02-18	Delivered	2026-02-21	70279	56899.80	318
65	2026-02-14	Delivered	2026-02-16	63364	49207.93	254
66	2025-11-04	Shipped	2025-11-11	13957	46663.50	164
67	2025-10-17	Delivered	2025-10-29	10319	44325.02	312
68	2026-01-31	Delivered	2026-02-06	82996	57898.01	306
69	2026-02-17	Pending	2026-02-27	10319	55536.05	472
70	2025-12-12	Delivered	2025-12-17	13957	64662.05	268
71	2025-11-29	Delivered	2025-12-03	41304	58819.38	230
72	2025-10-05	Shipped	2025-10-07	28549	84023.42	382
73	2025-11-19	Delivered	2025-11-24	97419	65734.01	320
74	2025-12-31	Shipped	2026-01-10	78406	70427.95	282
75	2026-01-14	Delivered	2026-01-17	48870	38130.46	154
76	2026-02-25	Pending	2026-03-09	73557	52294.97	166
77	2026-01-08	Delivered	2026-01-17	13688	53998.53	216
78	2026-02-17	Delivered	2026-02-23	63364	36772.14	192
79	2025-11-28	Shipped	2025-12-06	78958	55437.88	378
80	2026-03-17	Delivered	2026-03-27	64169	48392.33	314
81	2026-02-20	Delivered	2026-02-27	44316	120405.23	338
82	2025-10-16	Delivered	2025-10-25	81518	74394.42	260
83	2025-11-16	Delivered	2025-11-28	41304	44519.01	154
84	2025-09-30	Shipped	2025-10-09	37855	84019.60	260
85	2025-11-03	Pending	2025-11-05	77008	66876.60	324
86	2026-03-24	Pending	2026-04-05	63364	68226.06	342
87	2025-11-08	Delivered	2025-11-19	10319	34633.26	212
88	2026-03-26	Pending	2026-03-30	67749	112448.43	340
89	2025-12-17	Delivered	2025-12-22	97641	39152.60	316
90	2026-02-05	Delivered	2026-02-11	67749	72975.29	242
91	2025-10-18	Pending	2025-10-20	63364	50282.59	278
92	2025-12-20	Delivered	2026-01-01	13957	54585.97	196
93	2026-02-23	Delivered	2026-02-28	33455	73096.01	304
94	2025-12-15	Shipped	2025-12-27	84386	74901.27	374
95	2026-03-08	Pending	2026-03-14	80534	43810.37	252
96	2026-02-12	Delivered	2026-02-23	44735	110758.79	440
97	2026-02-16	Delivered	2026-02-26	48870	34012.41	152
98	2026-03-16	Pending	2026-03-25	82996	56658.17	304
99	2025-12-31	Shipped	2026-01-03	29919	107364.50	318
100	2026-02-01	Delivered	2026-02-08	97419	46845.01	258
\.


--
-- TOC entry 5054 (class 0 OID 16586)
-- Dependencies: 223
-- Data for Name: suppliers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.suppliers (s_id, s_address, s_name, s_email, s_phone) FROM stdin;
28566	Realblab	csmoughton0@amazonaws.com	37922 International Terrace	176-493-1584
29844	Skipfire	khusby1@simplemachines.org	8802 Cordelia Way	483-614-0834
82996	Snaptags	mspafford2@nationalgeographic.com	119 Maple Wood Court	657-572-9880
93377	Vinder	sandrysiak3@wp.com	17 Macpherson Plaza	318-755-6136
44735	Oloo	avint4@abc.net.au	6274 Logan Terrace	614-191-5822
91992	Gabcube	wridgway5@cnet.com	288 Jackson Park	972-849-2107
54458	Wordpedia	cocannan6@nbcnews.com	3255 Muir Crossing	907-429-8866
78406	Linkbridge	hmenguy7@topsy.com	92 Jackson Alley	882-785-4609
30437	Ainyx	fcritten8@tripod.com	40634 Lake View Street	159-397-3684
22398	Edgeclub	blinfoot9@rakuten.co.jp	952 Portage Road	155-644-7750
28741	Trilia	acureea@ocn.ne.jp	31474 Dottie Way	993-157-1687
55508	Kamba	dthomsb@cam.ac.uk	9 Vermont Way	105-406-8650
80534	Yamia	afyshc@comcast.net	34 Oxford Point	199-691-6369
67749	Mybuzz	hsmeald@businessinsider.com	6613 Graceland Terrace	845-564-5789
33455	Tagfeed	abushille@mashable.com	938 Mayer Lane	189-111-0334
78958	Cogilith	klarozef@creativecommons.org	0 Talmadge Drive	407-742-9362
21136	Quamba	cziemeg@google.nl	1 Thierer Point	480-150-6086
13957	Fivebridge	akidstounh@privacy.gov.au	7695 Mosinee Terrace	881-433-6995
21241	Oyondu	ecayseri@bravesites.com	956 Bayside Place	198-544-3714
77699	Skiba	mnovelloj@tinypic.com	0 Fulton Plaza	264-431-7626
15044	Tazz	kwillimentk@youku.com	4 Anniversary Lane	456-541-6821
81877	Twinder	seagleshaml@archive.org	69 Fairview Street	794-621-1971
63364	Kare	tcracoem@opensource.org	7 Calypso Avenue	894-255-0590
29919	Vinder	sblindern@sfgate.com	726 Calypso Court	429-526-5918
77008	Buzzbean	lhuffero@miitbeian.gov.cn	79 Hintze Place	994-367-3591
45992	Realfire	bbielfeldp@bbc.co.uk	01 Kipling Avenue	542-698-1964
50779	Flashspan	atrudeq@scribd.com	1 Stone Corner Trail	151-325-1558
28179	Realbridge	vcosstickr@ustream.tv	456 Walton Circle	419-108-4420
10319	Kwinu	rskrzynskis@bloglovin.com	59 Morningstar Parkway	286-740-0462
81518	Trudoo	poldcroftt@ted.com	5793 Nova Court	151-798-0191
48870	Voolith	dbaldersonu@ameblo.jp	081 Golf View Plaza	757-790-3030
97419	Abatz	rgallemorev@cdbaby.com	95736 Miller Plaza	634-810-9050
70279	Zazio	inannettiw@shareasale.com	62670 Kropf Park	452-453-2524
37855	Midel	wdoucettex@dot.gov	9045 Farmco Street	911-954-0211
80093	Twitterlist	truppeley@trellian.com	905 Little Fleur Avenue	707-981-1473
97641	Tekfly	rtaverinerz@mlb.com	6 Waubesa Lane	721-745-8238
84005	Realmix	fstack10@spotify.com	23 Graceland Point	382-441-2412
19800	Tagpad	jodornan11@ihg.com	756 Merry Drive	414-577-7983
56622	Viva	sschutt12@vinaora.com	53 Jenna Court	449-504-0636
41304	Feedfire	rcovotti13@reddit.com	59592 Eliot Street	566-598-2707
31386	Mita	gtwelve14@eventbrite.com	423 Tennyson Plaza	569-133-9211
28549	Realpoint	wschowenburg15@bbc.co.uk	07201 Bultman Point	890-620-8429
84386	Dynazzy	lfoxhall16@blogspot.com	97 Norway Maple Court	836-440-1660
76308	Oloo	nlargen17@photobucket.com	70869 Armistice Plaza	388-388-5200
38189	Meemm	kdessent18@unesco.org	4046 Warner Junction	560-257-5879
64169	Roomm	ksangra19@addthis.com	7 Sherman Center	576-500-1457
44316	Voomm	wrosenauer1a@shareasale.com	1 Prairie Rose Terrace	512-942-7166
13688	BlogXS	rzoanetti1b@imageshack.us	172 Starling Crossing	736-111-1044
13152	Devpulse	ccranny1c@youtu.be	1 Montana Center	958-580-7773
73557	Photospace	dlott1d@illinois.edu	44576 Bartelt Alley	185-915-3325
\.


--
-- TOC entry 5050 (class 0 OID 16545)
-- Dependencies: 219
-- Data for Name: warehouses; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.warehouses (w_id, w_location, capacity, w_phone, manager_name) FROM stdin;
1	Tel Aviv	839	07-7173206	Avi Cohen
2	Jerusalem	677	04-6311962	Maya Levi
3	Haifa	702	08-3581432	Yossi Mizrahi
4	Rishon LeZion	914	06-4366324	Noa Katz
5	Petah Tikva	779	03-6104625	Itay Peretz
6	Ashdod	609	08-1713453	Ronit Ashkenazi
7	Netanya	549	08-7284142	David Biton
8	Beersheba	510	06-2627051	Shira Elbaz
9	Holon	949	08-9931409	Omer Golan
10	Bnei Brak	894	08-6262714	Tali Hadad
11	Ramat Gan	532	06-5625777	Eitan Berger
12	Rehovot	815	08-6262546	Michal Ohayon
13	Ashkelon	515	09-4262843	Guy Shapiro
14	Bat Yam	549	06-5262907	Adi Friedman
15	Beit Shemesh	539	09-1499287	Lior Segal
\.


--
-- TOC entry 4885 (class 2606 OID 16556)
-- Name: category category_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.category
    ADD CONSTRAINT category_pkey PRIMARY KEY (c_id);


--
-- TOC entry 4895 (class 2606 OID 16611)
-- Name: order_items order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (order_items_id);


--
-- TOC entry 4889 (class 2606 OID 16575)
-- Name: product_variants product_variants_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_variants
    ADD CONSTRAINT product_variants_pkey PRIMARY KEY (v_id);


--
-- TOC entry 4887 (class 2606 OID 16564)
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (p_id);


--
-- TOC entry 4893 (class 2606 OID 16598)
-- Name: stock_orders stock_orders_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_orders
    ADD CONSTRAINT stock_orders_pkey PRIMARY KEY (order_id);


--
-- TOC entry 4891 (class 2606 OID 16592)
-- Name: suppliers suppliers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_pkey PRIMARY KEY (s_id);


--
-- TOC entry 4883 (class 2606 OID 16550)
-- Name: warehouses warehouses_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.warehouses
    ADD CONSTRAINT warehouses_pkey PRIMARY KEY (w_id);


--
-- TOC entry 4902 (class 2620 OID 16822)
-- Name: order_items trg_update_order_totals; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_update_order_totals AFTER INSERT OR DELETE OR UPDATE ON public.order_items FOR EACH ROW EXECUTE FUNCTION public.update_order_totals();


--
-- TOC entry 4900 (class 2606 OID 16612)
-- Name: order_items order_items_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.stock_orders(order_id);


--
-- TOC entry 4901 (class 2606 OID 16617)
-- Name: order_items order_items_v_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_v_id_fkey FOREIGN KEY (v_id) REFERENCES public.product_variants(v_id);


--
-- TOC entry 4897 (class 2606 OID 16576)
-- Name: product_variants product_variants_p_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_variants
    ADD CONSTRAINT product_variants_p_id_fkey FOREIGN KEY (p_id) REFERENCES public.products(p_id);


--
-- TOC entry 4898 (class 2606 OID 16581)
-- Name: product_variants product_variants_w_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_variants
    ADD CONSTRAINT product_variants_w_id_fkey FOREIGN KEY (w_id) REFERENCES public.warehouses(w_id);


--
-- TOC entry 4896 (class 2606 OID 16565)
-- Name: products products_c_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_c_id_fkey FOREIGN KEY (c_id) REFERENCES public.category(c_id);


--
-- TOC entry 4899 (class 2606 OID 16599)
-- Name: stock_orders stock_orders_s_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_orders
    ADD CONSTRAINT stock_orders_s_id_fkey FOREIGN KEY (s_id) REFERENCES public.suppliers(s_id);


-- Completed on 2026-03-29 22:11:15

--
-- PostgreSQL database dump complete
--

\unrestrict lgNwb8LAxGpFmWWG0M9EmFhkfclW2Fip20NbKhBgtWHNRoA1J7rDKuOyHVdPTsA

