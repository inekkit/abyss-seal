extends RefCounted

# Digitized in the player's annotated arena image at 1311×863.
const REFERENCE_SIZE := Vector2(1311, 863)
const TILE_SIZE := 256
const ATLAS_COLUMNS := 4
const OUTLINES := [
	[
		Vector2(277, 410), Vector2(274, 403), Vector2(282, 392), Vector2(287, 375), Vector2(284, 370),
		Vector2(293, 356), Vector2(297, 345), Vector2(309, 333), Vector2(327, 323), Vector2(327, 310),
		Vector2(335, 308), Vector2(337, 299), Vector2(350, 292), Vector2(361, 283), Vector2(378, 276),
		Vector2(385, 264), Vector2(395, 245), Vector2(403, 237), Vector2(400, 220), Vector2(402, 207),
		Vector2(410, 198), Vector2(426, 192), Vector2(434, 180), Vector2(445, 176), Vector2(452, 179),
		Vector2(457, 188), Vector2(453, 200), Vector2(447, 210), Vector2(457, 219), Vector2(441, 241),
		Vector2(439, 253), Vector2(431, 262), Vector2(425, 278), Vector2(419, 293), Vector2(414, 303),
		Vector2(403, 306), Vector2(396, 315), Vector2(389, 319), Vector2(386, 328), Vector2(373, 344),
		Vector2(359, 347), Vector2(346, 358), Vector2(344, 371), Vector2(335, 376), Vector2(324, 388),
		Vector2(316, 403), Vector2(305, 415), Vector2(294, 417), Vector2(284, 415),
	],
	[
		Vector2(897, 190), Vector2(900, 182), Vector2(910, 176), Vector2(931, 174), Vector2(943, 168),
		Vector2(967, 169), Vector2(992, 169), Vector2(1016, 170), Vector2(1044, 173), Vector2(1064, 168),
		Vector2(1082, 172), Vector2(1094, 178), Vector2(1097, 194), Vector2(1102, 211), Vector2(1106, 230),
		Vector2(1115, 248), Vector2(1116, 268), Vector2(1120, 281), Vector2(1130, 297), Vector2(1144, 305),
		Vector2(1151, 321), Vector2(1155, 337), Vector2(1153, 354), Vector2(1145, 363), Vector2(1131, 361),
		Vector2(1120, 351), Vector2(1115, 333), Vector2(1110, 325), Vector2(1094, 327), Vector2(1078, 325),
		Vector2(1066, 331), Vector2(1053, 324), Vector2(1046, 317), Vector2(1047, 309), Vector2(1054, 299),
		Vector2(1072, 289), Vector2(1078, 273), Vector2(1069, 263), Vector2(1052, 260), Vector2(1036, 263),
		Vector2(1026, 258), Vector2(1019, 249), Vector2(1004, 242), Vector2(992, 246), Vector2(990, 255),
		Vector2(996, 266), Vector2(1011, 272), Vector2(1026, 276), Vector2(1030, 286), Vector2(1023, 288),
		Vector2(1012, 286), Vector2(1000, 283), Vector2(987, 275), Vector2(976, 268), Vector2(965, 266),
		Vector2(952, 272), Vector2(943, 263), Vector2(932, 252), Vector2(917, 250), Vector2(906, 245),
		Vector2(905, 235), Vector2(914, 224), Vector2(909, 213), Vector2(900, 205),
	],
	[
		Vector2(529, 384), Vector2(532, 367), Vector2(540, 349), Vector2(547, 337), Vector2(560, 324),
		Vector2(574, 314), Vector2(588, 309), Vector2(604, 306), Vector2(620, 300), Vector2(632, 301),
		Vector2(642, 305), Vector2(649, 315), Vector2(648, 327), Vector2(641, 339), Vector2(628, 342),
		Vector2(617, 339), Vector2(605, 341), Vector2(590, 347), Vector2(580, 354), Vector2(569, 369),
		Vector2(565, 381), Vector2(565, 393), Vector2(560, 400), Vector2(549, 400), Vector2(538, 395),
	],
	[
		Vector2(694, 311), Vector2(701, 303), Vector2(712, 298), Vector2(726, 301), Vector2(739, 307),
		Vector2(753, 307), Vector2(769, 313), Vector2(782, 320), Vector2(792, 325), Vector2(804, 338),
		Vector2(808, 350), Vector2(813, 363), Vector2(818, 382), Vector2(816, 398), Vector2(812, 408),
		Vector2(803, 416), Vector2(790, 419), Vector2(781, 416), Vector2(775, 408), Vector2(775, 393),
		Vector2(781, 378), Vector2(778, 367), Vector2(771, 355), Vector2(758, 347), Vector2(744, 341),
		Vector2(728, 334), Vector2(712, 333), Vector2(701, 332), Vector2(695, 327),
	],
	[
		Vector2(539, 482), Vector2(541, 469), Vector2(546, 456), Vector2(551, 445), Vector2(561, 437),
		Vector2(571, 438), Vector2(578, 443), Vector2(581, 454), Vector2(578, 468), Vector2(580, 480),
		Vector2(586, 490), Vector2(598, 495), Vector2(607, 502), Vector2(618, 505), Vector2(632, 506),
		Vector2(637, 512), Vector2(632, 522), Vector2(620, 529), Vector2(604, 530), Vector2(589, 528),
		Vector2(578, 529), Vector2(566, 524), Vector2(553, 515), Vector2(545, 505), Vector2(540, 495),
	],
	[
		Vector2(690, 518), Vector2(695, 508), Vector2(705, 500), Vector2(720, 495), Vector2(735, 495),
		Vector2(744, 490), Vector2(752, 480), Vector2(758, 467), Vector2(764, 453), Vector2(773, 443),
		Vector2(783, 438), Vector2(796, 442), Vector2(803, 450), Vector2(807, 462), Vector2(810, 477),
		Vector2(806, 492), Vector2(801, 504), Vector2(792, 516), Vector2(780, 527), Vector2(769, 531),
		Vector2(752, 534), Vector2(735, 536), Vector2(718, 534), Vector2(703, 532), Vector2(693, 527),
	],
	[
		Vector2(250, 545), Vector2(262, 540), Vector2(275, 536), Vector2(287, 531), Vector2(296, 523),
		Vector2(311, 516), Vector2(327, 515), Vector2(337, 520), Vector2(352, 521), Vector2(365, 524),
		Vector2(377, 524), Vector2(385, 530), Vector2(389, 541), Vector2(389, 552), Vector2(383, 560),
		Vector2(380, 570), Vector2(386, 576), Vector2(379, 581), Vector2(384, 590), Vector2(378, 600),
		Vector2(368, 604), Vector2(374, 610), Vector2(365, 617), Vector2(354, 619), Vector2(350, 624),
		Vector2(340, 622), Vector2(331, 634), Vector2(325, 639), Vector2(317, 634), Vector2(305, 636),
		Vector2(295, 632), Vector2(288, 625), Vector2(279, 624), Vector2(278, 617), Vector2(283, 612),
		Vector2(282, 602), Vector2(294, 601), Vector2(290, 594), Vector2(277, 595), Vector2(273, 588),
		Vector2(280, 583), Vector2(286, 578), Vector2(277, 572), Vector2(266, 571), Vector2(263, 565),
		Vector2(270, 558), Vector2(268, 553), Vector2(255, 550),
	],
	[
		Vector2(977, 531), Vector2(980, 526), Vector2(987, 521), Vector2(992, 521), Vector2(993, 525),
		Vector2(988, 531), Vector2(981, 535), Vector2(977, 535),
	],
	[
		Vector2(961, 584), Vector2(964, 579), Vector2(971, 575), Vector2(976, 577), Vector2(976, 581),
		Vector2(972, 587), Vector2(966, 589), Vector2(962, 587),
	],
	[
		Vector2(1065, 601), Vector2(1069, 597), Vector2(1073, 599), Vector2(1074, 603), Vector2(1070, 607),
		Vector2(1066, 607), Vector2(1064, 604),
	],
]
