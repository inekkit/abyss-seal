extends RefCounted

# Контуры пропастей зафиксированы по референсу арены размером 749 × 572. Пол использует основную текстуру игры.
const REFERENCE_CENTER := Vector2(378, 257)
const WORLD_UNITS_PER_PIXEL := 3.58

const OPENINGS := [
	[preload("res://art/arena/reference-fissures/northwest.png"), Vector2(89, 54), [
		Vector2(102, 211), Vector2(105, 195), Vector2(99, 186), Vector2(116, 181), Vector2(123, 173), Vector2(132, 175),
		Vector2(144, 166), Vector2(150, 153), Vector2(151, 143), Vector2(165, 138), Vector2(183, 133), Vector2(196, 125),
		Vector2(197, 116), Vector2(188, 112), Vector2(205, 103), Vector2(220, 96), Vector2(228, 87), Vector2(226, 81),
		Vector2(239, 76), Vector2(249, 78), Vector2(260, 72), Vector2(271, 72), Vector2(286, 64), Vector2(278, 74),
		Vector2(268, 79), Vector2(262, 87), Vector2(258, 97), Vector2(254, 111), Vector2(240, 119), Vector2(229, 126),
		Vector2(220, 132), Vector2(225, 136), Vector2(213, 148), Vector2(212, 159), Vector2(201, 166), Vector2(191, 174),
		Vector2(176, 181), Vector2(161, 189), Vector2(151, 194), Vector2(145, 208), Vector2(135, 217), Vector2(124, 221),
		Vector2(111, 218),
	]],
	[preload("res://art/arena/reference-fissures/northeast.png"), Vector2(512, 70), [
		Vector2(522, 88), Vector2(543, 85), Vector2(556, 86), Vector2(565, 80), Vector2(576, 81), Vector2(581, 89),
		Vector2(591, 90), Vector2(603, 96), Vector2(610, 106), Vector2(621, 111), Vector2(632, 108), Vector2(646, 114),
		Vector2(657, 115), Vector2(666, 112), Vector2(657, 122), Vector2(651, 128), Vector2(658, 136), Vector2(653, 148),
		Vector2(643, 154), Vector2(632, 159), Vector2(619, 159), Vector2(607, 154), Vector2(595, 147), Vector2(586, 138),
		Vector2(577, 130), Vector2(571, 121), Vector2(564, 113), Vector2(556, 110), Vector2(550, 104), Vector2(540, 99),
		Vector2(535, 94),
	]],
	[preload("res://art/arena/reference-fissures/southwest.png"), Vector2(82, 341), [
		Vector2(92, 375), Vector2(101, 370), Vector2(109, 361), Vector2(118, 360), Vector2(122, 352), Vector2(131, 351),
		Vector2(141, 357), Vector2(147, 360), Vector2(157, 362), Vector2(164, 368), Vector2(177, 373), Vector2(189, 377),
		Vector2(173, 383), Vector2(165, 387), Vector2(153, 389), Vector2(139, 397), Vector2(132, 404), Vector2(122, 402),
		Vector2(111, 399), Vector2(105, 392), Vector2(100, 385),
	]],
	[preload("res://art/arena/reference-fissures/southeast.png"), Vector2(379, 310), [
		Vector2(391, 499), Vector2(407, 488), Vector2(411, 481), Vector2(426, 476), Vector2(435, 469), Vector2(447, 456),
		Vector2(448, 448), Vector2(434, 444), Vector2(454, 442), Vector2(474, 436), Vector2(486, 432), Vector2(497, 421),
		Vector2(506, 413), Vector2(500, 405), Vector2(498, 399), Vector2(508, 397), Vector2(521, 391), Vector2(529, 390),
		Vector2(534, 395), Vector2(547, 395), Vector2(558, 396), Vector2(570, 391), Vector2(575, 380), Vector2(579, 374),
		Vector2(593, 367), Vector2(609, 363), Vector2(624, 357), Vector2(633, 347), Vector2(633, 337), Vector2(646, 326),
		Vector2(654, 326), Vector2(670, 322), Vector2(659, 330), Vector2(678, 332), Vector2(687, 326), Vector2(677, 339),
		Vector2(669, 346), Vector2(664, 359), Vector2(653, 367), Vector2(641, 372), Vector2(634, 379), Vector2(630, 392),
		Vector2(622, 397), Vector2(610, 403), Vector2(607, 418), Vector2(599, 429), Vector2(597, 439), Vector2(585, 445),
		Vector2(578, 454), Vector2(566, 455), Vector2(555, 454), Vector2(544, 452), Vector2(530, 455), Vector2(517, 452),
		Vector2(509, 458), Vector2(498, 470), Vector2(484, 474), Vector2(475, 482), Vector2(465, 484), Vector2(451, 487),
		Vector2(441, 490), Vector2(430, 493), Vector2(420, 492), Vector2(413, 489),
	]],
	[preload("res://art/arena/reference-fissures/inner-northwest.png"), Vector2(295, 186), [
		Vector2(301, 217), Vector2(309, 209), Vector2(316, 203), Vector2(324, 201), Vector2(334, 198), Vector2(345, 193),
		Vector2(351, 192), Vector2(350, 195), Vector2(341, 202), Vector2(332, 207), Vector2(323, 211), Vector2(315, 216),
	]],
	[preload("res://art/arena/reference-fissures/inner-northeast.png"), Vector2(408, 184), [
		Vector2(414, 190), Vector2(425, 193), Vector2(437, 196), Vector2(446, 200), Vector2(453, 202), Vector2(458, 208),
		Vector2(464, 215), Vector2(462, 219), Vector2(453, 218), Vector2(446, 215), Vector2(436, 213), Vector2(428, 206),
		Vector2(422, 201),
	]],
	[preload("res://art/arena/reference-fissures/inner-southwest.png"), Vector2(297, 282), [
		Vector2(303, 288), Vector2(312, 290), Vector2(319, 296), Vector2(327, 300), Vector2(337, 303), Vector2(343, 308),
		Vector2(349, 318), Vector2(345, 325), Vector2(336, 325), Vector2(330, 319), Vector2(322, 316), Vector2(314, 309),
		Vector2(310, 301),
	]],
	[preload("res://art/arena/reference-fissures/inner-southeast.png"), Vector2(395, 284), [
		Vector2(401, 332), Vector2(408, 326), Vector2(418, 317), Vector2(426, 307), Vector2(434, 305), Vector2(443, 301),
		Vector2(453, 294), Vector2(461, 290), Vector2(456, 300), Vector2(450, 305), Vector2(442, 312), Vector2(434, 318),
		Vector2(430, 322), Vector2(421, 325), Vector2(414, 329),
	]],
]

const CRACKS := [
	[preload("res://art/arena/reference-fissures/details/crack-northwest.png"), Vector2(47, 71)],
	[preload("res://art/arena/reference-fissures/details/crack-north.png"), Vector2(423, 111)],
	[preload("res://art/arena/reference-fissures/details/crack-east.png"), Vector2(605, 219)],
	[preload("res://art/arena/reference-fissures/details/crack-west.png"), Vector2(43, 270)],
	[preload("res://art/arena/reference-fissures/details/crack-south.png"), Vector2(219, 377)],
	[preload("res://art/arena/reference-fissures/details/crack-southwest.png"), Vector2(39, 477)],
]
