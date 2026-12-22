-- MySQL dump 10.13  Distrib 8.0.46, for Linux (x86_64)
--
-- Host: localhost    Database: course_registration_db
-- ------------------------------------------------------
-- Server version	8.0.46-0ubuntu0.24.04.6

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `course_registration_db`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `course_registration_db` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `course_registration_db`;

--
-- Table structure for table `course_sections`
--

DROP TABLE IF EXISTS `course_sections`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `course_sections` (
  `section_id` int NOT NULL AUTO_INCREMENT,
  `course_id` int NOT NULL,
  `semester_id` int NOT NULL,
  `lecturer_id` int NOT NULL,
  `section_number` tinyint NOT NULL DEFAULT '1',
  `classroom` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `capacity` smallint NOT NULL DEFAULT '40',
  PRIMARY KEY (`section_id`),
  UNIQUE KEY `uq_sections_course_semester_number` (`course_id`,`semester_id`,`section_number`),
  KEY `fk_sections_semester` (`semester_id`),
  KEY `fk_sections_lecturer` (`lecturer_id`),
  CONSTRAINT `fk_sections_course` FOREIGN KEY (`course_id`) REFERENCES `courses` (`course_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_sections_lecturer` FOREIGN KEY (`lecturer_id`) REFERENCES `lecturers` (`lecturer_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_sections_semester` FOREIGN KEY (`semester_id`) REFERENCES `semesters` (`semester_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_sections_capacity` CHECK ((`capacity` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `course_sections`
--

LOCK TABLES `course_sections` WRITE;
/*!40000 ALTER TABLE `course_sections` DISABLE KEYS */;
INSERT INTO `course_sections` VALUES (1,1,1,1,1,'A101',40),(2,1,1,2,2,'A102',40),(3,9,1,6,1,'B201',50),(4,5,1,3,1,'C301',35),(5,2,2,1,1,'A101',40),(6,4,2,2,1,'A205',30),(7,7,2,5,1,'B104',35),(8,1,2,2,1,'A102',40),(9,6,2,4,1,'C302',30),(10,3,3,1,1,'A101',40),(11,3,3,2,2,'A102',40),(12,6,3,4,1,'C302',30),(13,8,3,5,1,'B104',35),(14,5,3,3,1,'C301',35);
/*!40000 ALTER TABLE `course_sections` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `courses`
--

DROP TABLE IF EXISTS `courses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `courses` (
  `course_id` int NOT NULL AUTO_INCREMENT,
  `course_code` varchar(15) COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `credits` tinyint NOT NULL,
  `department_id` int NOT NULL,
  PRIMARY KEY (`course_id`),
  UNIQUE KEY `uq_courses_code` (`course_code`),
  KEY `fk_courses_department` (`department_id`),
  CONSTRAINT `fk_courses_department` FOREIGN KEY (`department_id`) REFERENCES `departments` (`department_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_courses_credits` CHECK ((`credits` between 1 and 6))
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `courses`
--

LOCK TABLES `courses` WRITE;
/*!40000 ALTER TABLE `courses` DISABLE KEYS */;
INSERT INTO `courses` VALUES (1,'CS101','Introduction to Programming',4,1),(2,'CS201','Data Structures and Algorithms',4,1),(3,'CS301','Database Fundamentals and Systems',3,1),(4,'CS310','Computer Networks',3,1),(5,'SE210','Software Engineering Principles',3,2),(6,'SE320','Mobile Application Development',3,2),(7,'IS220','Systems Analysis and Design',3,3),(8,'IS330','Information Security',2,3),(9,'MA101','Calculus I',4,4),(10,'MA210','Discrete Mathematics',3,4);
/*!40000 ALTER TABLE `courses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `departments`
--

DROP TABLE IF EXISTS `departments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `departments` (
  `department_id` int NOT NULL AUTO_INCREMENT,
  `dept_code` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `dept_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`department_id`),
  UNIQUE KEY `uq_departments_code` (`dept_code`),
  UNIQUE KEY `uq_departments_name` (`dept_name`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `departments`
--

LOCK TABLES `departments` WRITE;
/*!40000 ALTER TABLE `departments` DISABLE KEYS */;
INSERT INTO `departments` VALUES (1,'CS','Computer Science'),(2,'SE','Software Engineering'),(3,'IS','Information Systems'),(4,'MATH','Mathematics');
/*!40000 ALTER TABLE `departments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `enrollments`
--

DROP TABLE IF EXISTS `enrollments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `enrollments` (
  `enrollment_id` int NOT NULL AUTO_INCREMENT,
  `student_id` int NOT NULL,
  `section_id` int NOT NULL,
  `status` varchar(12) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Registered',
  `coursework_score` decimal(5,2) DEFAULT NULL,
  `exam_score` decimal(5,2) DEFAULT NULL,
  PRIMARY KEY (`enrollment_id`),
  UNIQUE KEY `uq_enrollments_student_section` (`student_id`,`section_id`),
  KEY `fk_enrollments_section` (`section_id`),
  CONSTRAINT `fk_enrollments_section` FOREIGN KEY (`section_id`) REFERENCES `course_sections` (`section_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_enrollments_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_enrollments_coursework` CHECK ((`coursework_score` between 0 and 40)),
  CONSTRAINT `chk_enrollments_exam` CHECK ((`exam_score` between 0 and 60)),
  CONSTRAINT `chk_enrollments_status` CHECK ((`status` in (_latin1'Registered',_latin1'Dropped',_latin1'Completed')))
) ENGINE=InnoDB AUTO_INCREMENT=128 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `enrollments`
--

LOCK TABLES `enrollments` WRITE;
/*!40000 ALTER TABLE `enrollments` DISABLE KEYS */;
INSERT INTO `enrollments` VALUES (1,21,1,'Completed',35.00,55.00),(2,24,1,'Completed',34.50,55.00),(3,25,1,'Completed',32.00,48.00),(4,29,1,'Completed',30.50,49.00),(5,14,1,'Completed',15.00,25.00),(6,22,2,'Completed',24.00,36.00),(7,23,2,'Completed',22.50,37.00),(8,26,2,'Completed',20.00,30.00),(9,28,2,'Completed',19.50,30.00),(10,15,2,'Completed',35.00,49.00),(11,16,2,'Completed',18.00,40.50),(12,27,3,'Completed',40.00,60.00),(13,21,3,'Completed',33.50,46.00),(14,24,3,'Completed',24.00,35.00),(15,22,3,'Completed',31.50,31.00),(16,19,3,'Completed',28.50,26.50),(17,11,3,'Completed',30.00,30.00),(18,12,3,'Dropped',NULL,NULL),(19,25,3,'Completed',30.50,54.50),(20,29,3,'Completed',38.50,52.50),(21,13,4,'Completed',19.50,47.00),(22,17,4,'Completed',26.50,29.50),(23,4,4,'Completed',31.00,48.50),(24,5,4,'Completed',40.00,39.50),(25,9,4,'Completed',38.00,10.00),(26,26,4,'Completed',27.50,41.50),(27,11,5,'Completed',36.50,32.00),(28,12,5,'Completed',29.00,41.00),(29,18,5,'Completed',28.50,33.50),(30,20,5,'Completed',24.50,46.50),(31,1,5,'Completed',24.00,36.50),(32,2,5,'Completed',35.50,49.00),(33,3,5,'Completed',30.00,30.00),(34,7,5,'Dropped',NULL,NULL),(35,1,6,'Completed',16.50,43.00),(36,2,6,'Completed',29.50,51.50),(37,3,6,'Completed',36.00,37.50),(38,7,6,'Completed',28.50,42.00),(39,10,6,'Completed',30.50,46.50),(40,11,6,'Completed',39.00,46.50),(41,12,6,'Completed',32.00,39.50),(42,6,7,'Completed',25.00,35.00),(43,15,7,'Completed',25.50,42.50),(44,16,7,'Completed',36.50,33.50),(45,23,7,'Completed',23.50,44.50),(46,28,7,'Completed',40.00,30.50),(47,14,8,'Completed',28.00,42.00),(48,20,8,'Completed',26.00,51.50),(49,16,8,'Completed',28.50,51.50),(50,4,9,'Completed',22.50,38.50),(51,5,9,'Completed',27.50,35.00),(52,9,9,'Completed',32.00,32.00),(53,13,9,'Completed',17.50,44.50),(54,1,10,'Registered',28.50,NULL),(55,2,10,'Registered',25.50,NULL),(56,3,10,'Registered',23.00,NULL),(57,7,10,'Registered',NULL,NULL),(58,10,10,'Registered',23.00,NULL),(59,11,10,'Registered',NULL,NULL),(60,12,11,'Registered',NULL,NULL),(61,14,11,'Registered',39.50,NULL),(62,18,11,'Registered',32.50,NULL),(63,20,11,'Dropped',NULL,NULL),(64,21,11,'Registered',NULL,NULL),(65,24,11,'Registered',NULL,NULL),(66,17,12,'Registered',15.00,NULL),(67,22,12,'Registered',NULL,NULL),(68,26,12,'Registered',NULL,NULL),(69,23,12,'Registered',34.50,NULL),(70,15,13,'Registered',38.00,NULL),(71,16,13,'Registered',29.00,NULL),(72,28,13,'Registered',18.00,NULL),(73,6,13,'Registered',31.00,NULL),(74,22,14,'Registered',NULL,NULL),(75,26,14,'Registered',NULL,NULL),(76,21,14,'Registered',NULL,NULL);
/*!40000 ALTER TABLE `enrollments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `lecturers`
--

DROP TABLE IF EXISTS `lecturers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `lecturers` (
  `lecturer_id` int NOT NULL AUTO_INCREMENT,
  `full_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `department_id` int NOT NULL,
  PRIMARY KEY (`lecturer_id`),
  UNIQUE KEY `uq_lecturers_email` (`email`),
  KEY `fk_lecturers_department` (`department_id`),
  CONSTRAINT `fk_lecturers_department` FOREIGN KEY (`department_id`) REFERENCES `departments` (`department_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `lecturers`
--

LOCK TABLES `lecturers` WRITE;
/*!40000 ALTER TABLE `lecturers` DISABLE KEYS */;
INSERT INTO `lecturers` VALUES (1,'Dr. Li Wei','li.wei@example.edu',1),(2,'Dr. Esi Owusu','esi.owusu@example.edu',1),(3,'Prof. Chen Yu','chen.yu@example.edu',2),(4,'Dr. Kofi Mensah','kofi.mensah@example.edu',2),(5,'Dr. Zhang Min','zhang.min@example.edu',3),(6,'Dr. Ama Asante','ama.asante@example.edu',4);
/*!40000 ALTER TABLE `lecturers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `semesters`
--

DROP TABLE IF EXISTS `semesters`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `semesters` (
  `semester_id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  PRIMARY KEY (`semester_id`),
  UNIQUE KEY `uq_semesters_name` (`name`),
  CONSTRAINT `chk_semesters_dates` CHECK ((`end_date` > `start_date`))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `semesters`
--

LOCK TABLES `semesters` WRITE;
/*!40000 ALTER TABLE `semesters` DISABLE KEYS */;
INSERT INTO `semesters` VALUES (1,'2025-2026 Autumn','2025-09-01','2026-01-15'),(2,'2025-2026 Spring','2026-02-23','2026-06-30'),(3,'2026-2027 Autumn','2026-09-07','2027-01-15');
/*!40000 ALTER TABLE `semesters` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `students`
--

DROP TABLE IF EXISTS `students`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `students` (
  `student_id` int NOT NULL AUTO_INCREMENT,
  `student_number` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `first_name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `admission_date` date NOT NULL,
  `department_id` int NOT NULL,
  PRIMARY KEY (`student_id`),
  UNIQUE KEY `uq_students_number` (`student_number`),
  UNIQUE KEY `uq_students_email` (`email`),
  KEY `fk_students_department` (`department_id`),
  CONSTRAINT `fk_students_department` FOREIGN KEY (`department_id`) REFERENCES `departments` (`department_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `students`
--

LOCK TABLES `students` WRITE;
/*!40000 ALTER TABLE `students` DISABLE KEYS */;
INSERT INTO `students` VALUES (1,'S2023001','Kwame','Boateng','kwame.boateng@students.example.edu','2023-09-01',1),(2,'S2023002','Ama','Serwaa','ama.serwaa@students.example.edu','2023-09-01',1),(3,'S2023003','Yang','Liu','yang.liu@students.example.edu','2023-09-01',1),(4,'S2023004','Esi','Quaye','esi.quaye@students.example.edu','2023-09-01',2),(5,'S2023005','Yaw','Darko','yaw.darko@students.example.edu','2023-09-01',2),(6,'S2023006','Xiao','Chen','xiao.chen@students.example.edu','2023-09-01',3),(7,'S2023007','Efua','Mensah','efua.mensah@students.example.edu','2023-09-01',1),(8,'S2023008','Kojo','Annan','kojo.annan@students.example.edu','2023-09-01',4),(9,'S2023009','Fang','Wang','fang.wang@students.example.edu','2023-09-01',2),(10,'S2023010','Abena','Osei','abena.osei@students.example.edu','2023-09-01',1),(11,'S2024011','Nana','Yeboah','nana.yeboah@students.example.edu','2024-09-02',1),(12,'S2024012','Lei','Zhao','lei.zhao@students.example.edu','2024-09-02',1),(13,'S2024013','Akosua','Frimpong','akosua.frimpong@students.example.edu','2024-09-02',2),(14,'S2024014','Kofi','Adjei','kofi.adjei@students.example.edu','2024-09-02',1),(15,'S2024015','Lin','Mei','lin.mei@students.example.edu','2024-09-02',3),(16,'S2024016','Yaa','Asantewaa','yaa.asantewaa@students.example.edu','2024-09-02',3),(17,'S2024017','Daniel','Tetteh','daniel.tetteh@students.example.edu','2024-09-02',2),(18,'S2024018','Hao','Sun','hao.sun@students.example.edu','2024-09-02',1),(19,'S2024019','Adwoa','Boakye','adwoa.boakye@students.example.edu','2024-09-02',4),(20,'S2024020','Ibrahim','Musah','ibrahim.musah@students.example.edu','2024-09-02',1),(21,'S2025021','Qing','Zhou','qing.zhou@students.example.edu','2025-09-01',1),(22,'S2025022','Gifty','Ansah','gifty.ansah@students.example.edu','2025-09-01',2),(23,'S2025023','Samuel','Ofori','samuel.ofori@students.example.edu','2025-09-01',3),(24,'S2025024','Ting','Huang','ting.huang@students.example.edu','2025-09-01',1),(25,'S2025025','Kwesi','Appiah','kwesi.appiah@students.example.edu','2025-09-01',1),(26,'S2025026','Na','Li','na.li@students.example.edu','2025-09-01',2),(27,'S2025027','Naa','Lamiokor','naa.lamiokor@students.example.edu','2025-09-01',4),(28,'S2025028','Emmanuel','Nti','emmanuel.nti@students.example.edu','2025-09-01',3),(29,'S2025029','Jing','Xu','jing.xu@students.example.edu','2025-09-01',1),(30,'S2025030','Rita','Danso','rita.danso@students.example.edu','2025-09-01',4);
/*!40000 ALTER TABLE `students` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `v_my_transcript`
--

DROP TABLE IF EXISTS `v_my_transcript`;
/*!50001 DROP VIEW IF EXISTS `v_my_transcript`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_my_transcript` AS SELECT 
 1 AS `semester`,
 1 AS `course_code`,
 1 AS `title`,
 1 AS `credits`,
 1 AS `section_number`,
 1 AS `lecturer`,
 1 AS `status`,
 1 AS `coursework_score`,
 1 AS `exam_score`,
 1 AS `total_score`,
 1 AS `grade`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_section_summary`
--

DROP TABLE IF EXISTS `v_section_summary`;
/*!50001 DROP VIEW IF EXISTS `v_section_summary`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_section_summary` AS SELECT 
 1 AS `section_id`,
 1 AS `semester`,
 1 AS `course_code`,
 1 AS `section_number`,
 1 AS `lecturer`,
 1 AS `capacity`,
 1 AS `enrolled`,
 1 AS `seats_left`,
 1 AS `avg_total`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_student_summary`
--

DROP TABLE IF EXISTS `v_student_summary`;
/*!50001 DROP VIEW IF EXISTS `v_student_summary`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_student_summary` AS SELECT 
 1 AS `student_number`,
 1 AS `student_name`,
 1 AS `dept_code`,
 1 AS `completed_courses`,
 1 AS `credits_earned`,
 1 AS `weighted_avg`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_student_transcript`
--

DROP TABLE IF EXISTS `v_student_transcript`;
/*!50001 DROP VIEW IF EXISTS `v_student_transcript`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_student_transcript` AS SELECT 
 1 AS `student_id`,
 1 AS `student_number`,
 1 AS `student_name`,
 1 AS `semester`,
 1 AS `semester_start`,
 1 AS `course_code`,
 1 AS `title`,
 1 AS `credits`,
 1 AS `section_number`,
 1 AS `lecturer`,
 1 AS `status`,
 1 AS `coursework_score`,
 1 AS `exam_score`,
 1 AS `total_score`,
 1 AS `grade`*/;
SET character_set_client = @saved_cs_client;

--
-- Dumping routines for database 'course_registration_db'
--
/*!50003 DROP PROCEDURE IF EXISTS `register_me` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE  PROCEDURE `register_me`(
    IN p_course_code    VARCHAR(15),
    IN p_section_number TINYINT,
    IN p_semester_name  VARCHAR(30)
)
BEGIN
    CALL register_student(SUBSTRING_INDEX(USER(), '@', 1),
                          p_course_code, p_section_number, p_semester_name);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `register_student` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE  PROCEDURE `register_student`(
    IN p_student_number VARCHAR(20),
    IN p_course_code    VARCHAR(15),
    IN p_section_number TINYINT,
    IN p_semester_name  VARCHAR(30)
)
BEGIN
    DECLARE v_student_id INT DEFAULT NULL;
    DECLARE v_section_id INT DEFAULT NULL;
    DECLARE v_capacity   INT DEFAULT NULL;
    DECLARE v_enrolled   INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT student_id INTO v_student_id
    FROM students
    WHERE student_number = p_student_number;

    SELECT cs.section_id, cs.capacity INTO v_section_id, v_capacity
    FROM course_sections AS cs
    JOIN courses   AS c   ON c.course_id    = cs.course_id
    JOIN semesters AS sem ON sem.semester_id = cs.semester_id
    WHERE c.course_code = p_course_code
      AND cs.section_number = p_section_number
      AND sem.name = p_semester_name
    FOR UPDATE OF cs;

    IF v_student_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Student not found';
    END IF;

    IF v_section_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Section not found';
    END IF;

    SELECT COUNT(*) INTO v_enrolled
    FROM enrollments
    WHERE section_id = v_section_id
      AND status IN ('Registered', 'Completed');

    IF v_enrolled >= v_capacity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Section is full';
    END IF;

    INSERT INTO enrollments (student_id, section_id)
    VALUES (v_student_id, v_section_id);

    COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Current Database: `course_registration_db`
--

USE `course_registration_db`;

--
-- Final view structure for view `v_my_transcript`
--

/*!50001 DROP VIEW IF EXISTS `v_my_transcript`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = latin1 */;
/*!50001 SET character_set_results     = latin1 */;
/*!50001 SET collation_connection      = latin1_swedish_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013  SQL SECURITY DEFINER */
/*!50001 VIEW `v_my_transcript` AS select `v_student_transcript`.`semester` AS `semester`,`v_student_transcript`.`course_code` AS `course_code`,`v_student_transcript`.`title` AS `title`,`v_student_transcript`.`credits` AS `credits`,`v_student_transcript`.`section_number` AS `section_number`,`v_student_transcript`.`lecturer` AS `lecturer`,`v_student_transcript`.`status` AS `status`,`v_student_transcript`.`coursework_score` AS `coursework_score`,`v_student_transcript`.`exam_score` AS `exam_score`,`v_student_transcript`.`total_score` AS `total_score`,`v_student_transcript`.`grade` AS `grade` from `v_student_transcript` where (`v_student_transcript`.`student_number` = substring_index(user(),'@',1)) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_section_summary`
--

/*!50001 DROP VIEW IF EXISTS `v_section_summary`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013  SQL SECURITY DEFINER */
/*!50001 VIEW `v_section_summary` AS select `cs`.`section_id` AS `section_id`,`sem`.`name` AS `semester`,`c`.`course_code` AS `course_code`,`cs`.`section_number` AS `section_number`,`l`.`full_name` AS `lecturer`,`cs`.`capacity` AS `capacity`,count((case when (`e`.`status` in ('Registered','Completed')) then 1 end)) AS `enrolled`,(`cs`.`capacity` - count((case when (`e`.`status` in ('Registered','Completed')) then 1 end))) AS `seats_left`,round(avg((case when (`e`.`status` = 'Completed') then (`e`.`coursework_score` + `e`.`exam_score`) end)),1) AS `avg_total` from ((((`course_sections` `cs` join `courses` `c` on((`c`.`course_id` = `cs`.`course_id`))) join `semesters` `sem` on((`sem`.`semester_id` = `cs`.`semester_id`))) join `lecturers` `l` on((`l`.`lecturer_id` = `cs`.`lecturer_id`))) left join `enrollments` `e` on((`e`.`section_id` = `cs`.`section_id`))) group by `cs`.`section_id`,`sem`.`name`,`sem`.`start_date`,`c`.`course_code`,`cs`.`section_number`,`l`.`full_name`,`cs`.`capacity` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_student_summary`
--

/*!50001 DROP VIEW IF EXISTS `v_student_summary`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013  SQL SECURITY DEFINER */
/*!50001 VIEW `v_student_summary` AS select `st`.`student_number` AS `student_number`,concat(`st`.`first_name`,' ',`st`.`last_name`) AS `student_name`,`d`.`dept_code` AS `dept_code`,count((case when (`e`.`status` = 'Completed') then 1 end)) AS `completed_courses`,coalesce(sum((case when ((`e`.`status` = 'Completed') and ((`e`.`coursework_score` + `e`.`exam_score`) >= 50)) then `c`.`credits` end)),0) AS `credits_earned`,round((sum((case when (`e`.`status` = 'Completed') then ((`e`.`coursework_score` + `e`.`exam_score`) * `c`.`credits`) end)) / nullif(sum((case when (`e`.`status` = 'Completed') then `c`.`credits` end)),0)),2) AS `weighted_avg` from ((((`students` `st` join `departments` `d` on((`d`.`department_id` = `st`.`department_id`))) left join `enrollments` `e` on((`e`.`student_id` = `st`.`student_id`))) left join `course_sections` `cs` on((`cs`.`section_id` = `e`.`section_id`))) left join `courses` `c` on((`c`.`course_id` = `cs`.`course_id`))) group by `st`.`student_id`,`st`.`student_number`,`st`.`first_name`,`st`.`last_name`,`d`.`dept_code` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_student_transcript`
--

/*!50001 DROP VIEW IF EXISTS `v_student_transcript`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013  SQL SECURITY DEFINER */
/*!50001 VIEW `v_student_transcript` AS select `st`.`student_id` AS `student_id`,`st`.`student_number` AS `student_number`,concat(`st`.`first_name`,' ',`st`.`last_name`) AS `student_name`,`sem`.`name` AS `semester`,`sem`.`start_date` AS `semester_start`,`c`.`course_code` AS `course_code`,`c`.`title` AS `title`,`c`.`credits` AS `credits`,`cs`.`section_number` AS `section_number`,`l`.`full_name` AS `lecturer`,`e`.`status` AS `status`,`e`.`coursework_score` AS `coursework_score`,`e`.`exam_score` AS `exam_score`,(`e`.`coursework_score` + `e`.`exam_score`) AS `total_score`,(case when ((`e`.`coursework_score` is null) or (`e`.`exam_score` is null)) then NULL when ((`e`.`coursework_score` + `e`.`exam_score`) >= 90) then 'A' when ((`e`.`coursework_score` + `e`.`exam_score`) >= 80) then 'B' when ((`e`.`coursework_score` + `e`.`exam_score`) >= 70) then 'C' when ((`e`.`coursework_score` + `e`.`exam_score`) >= 60) then 'D' when ((`e`.`coursework_score` + `e`.`exam_score`) >= 50) then 'E' else 'F' end) AS `grade` from (((((`enrollments` `e` join `students` `st` on((`st`.`student_id` = `e`.`student_id`))) join `course_sections` `cs` on((`cs`.`section_id` = `e`.`section_id`))) join `courses` `c` on((`c`.`course_id` = `cs`.`course_id`))) join `semesters` `sem` on((`sem`.`semester_id` = `cs`.`semester_id`))) join `lecturers` `l` on((`l`.`lecturer_id` = `cs`.`lecturer_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-19  6:16:04
