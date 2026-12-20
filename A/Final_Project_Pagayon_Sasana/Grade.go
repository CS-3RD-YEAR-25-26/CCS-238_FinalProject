package main

import (
	"bufio"
	"fmt"
	"os"
	"strconv"
	"strings"
)

const passingGrade = 75.0

type Student struct {
	ID         string
	Name       string
	Quiz       float64
	Assignment float64
	Exam       float64
	FinalGrade float64
	Passed     bool
}

func calculateGrade(quiz, assignment, exam float64) (float64, bool) {
	final := (quiz * 0.30) + (assignment * 0.30) + (exam * 0.40)
	return final, final >= passingGrade
}

func isBackCommand(input string) bool {
	lower := strings.ToLower(strings.TrimSpace(input))
	return lower == "b" || lower == "back"
}

func readLine(reader *bufio.Reader, prompt string) (string, bool) {
	fmt.Print(prompt)
	text, _ := reader.ReadString('\n')
	trimmed := strings.TrimSpace(text)
	if isBackCommand(trimmed) {
		fmt.Println("Returning to main menu...")
		return "", false
	}
	return trimmed, true
}

func readScore(reader *bufio.Reader, label string) (float64, bool) {
	for {
		raw, ok := readLine(reader, fmt.Sprintf("Enter %s score (0-100, or 'b' to go back): ", label))
		if !ok {
			return 0, false
		}
		val, err := strconv.ParseFloat(raw, 64)
		if err != nil || val < 0 || val > 100 {
			fmt.Println("Invalid score. Enter a number between 0 and 100, or 'b' to go back.")
			continue
		}
		return val, true
	}
}

// findStudentIndex returns the slice index for a matching ID, or -1 if not found.
func findStudentIndex(students []Student, id string) int {
	for i, s := range students {
		if strings.EqualFold(s.ID, id) {
			return i
		}
	}
	return -1
}

func addStudent(reader *bufio.Reader, students *[]Student) {
	id, ok := readLine(reader, "Enter Student ID (or 'b' to go back): ")
	if !ok {
		return
	}
	if id == "" {
		fmt.Println("Student ID cannot be empty.")
		return
	}
	if findStudentIndex(*students, id) != -1 {
		fmt.Println("A student with that ID already exists.")
		return
	}

	name, ok := readLine(reader, "Enter Student Name (or 'b' to go back): ")
	if !ok {
		return
	}
	if name == "" {
		fmt.Println("Student name cannot be empty.")
		return
	}

	quiz, ok := readScore(reader, "Quiz")
	if !ok {
		return
	}
	assignment, ok := readScore(reader, "Assignment")
	if !ok {
		return
	}
	exam, ok := readScore(reader, "Final Exam")
	if !ok {
		return
	}

	final, passed := calculateGrade(quiz, assignment, exam)

	*students = append(*students, Student{
		ID:         id,
		Name:       name,
		Quiz:       quiz,
		Assignment: assignment,
		Exam:       exam,
		FinalGrade: final,
		Passed:     passed,
	})
	fmt.Println("Student record added successfully.")
}

func updateGrades(reader *bufio.Reader, students []Student) {
	id, ok := readLine(reader, "Enter Student ID to update grades (or 'b' to go back): ")
	if !ok {
		return
	}
	idx := findStudentIndex(students, id)
	if idx == -1 {
		fmt.Println("Student not found.")
		return
	}

	quiz, ok := readScore(reader, "new Quiz")
	if !ok {
		return
	}
	assignment, ok := readScore(reader, "new Assignment")
	if !ok {
		return
	}
	exam, ok := readScore(reader, "new Final Exam")
	if !ok {
		return
	}

	final, passed := calculateGrade(quiz, assignment, exam)
	students[idx].Quiz = quiz
	students[idx].Assignment = assignment
	students[idx].Exam = exam
	students[idx].FinalGrade = final
	students[idx].Passed = passed

	fmt.Println("Grades updated.")
}

func printStudentReport(s Student) {
	status := "FAILED"
	if s.Passed {
		status = "PASSED"
	}
	fmt.Printf("ID: %s | Name: %s | Q: %.1f | A: %.1f | E: %.1f | Final: %.2f | %s\n",
		s.ID, s.Name, s.Quiz, s.Assignment, s.Exam, s.FinalGrade, status)
}

func showStatistics(students []Student) {
	if len(students) == 0 {
		fmt.Println("No student records available.")
		return
	}

	sum := 0.0
	highest := students[0].FinalGrade
	lowest := students[0].FinalGrade

	for _, s := range students {
		sum += s.FinalGrade
		if s.FinalGrade > highest {
			highest = s.FinalGrade
		}
		if s.FinalGrade < lowest {
			lowest = s.FinalGrade
		}
	}

	avg := sum / float64(len(students))
	fmt.Printf("\nTotal Students : %d\n", len(students))
	fmt.Printf("Class Average  : %.2f\n", avg)
	fmt.Printf("Highest Grade  : %.2f\n", highest)
	fmt.Printf("Lowest Grade   : %.2f\n", lowest)
}

func main() {
	reader := bufio.NewReader(os.Stdin)
	var students []Student

	for {
		fmt.Println("\n================================")
		fmt.Println("     STUDENT GRADE SYSTEM")
		fmt.Println("================================")
		fmt.Println("1. Add Student")
		fmt.Println("2. Display Students")
		fmt.Println("3. Search Student")
		fmt.Println("4. Update Grades")
		fmt.Println("5. Class Statistics")
		fmt.Println("6. Exit")
		fmt.Println("(Tip: type 'b' or 'back' at any prompt to return here)")

		choice, ok := readLine(reader, "Enter your choice: ")
		if !ok {
			continue
		}

		switch choice {
		case "1":
			addStudent(reader, &students)
		case "2":
			if len(students) == 0 {
				fmt.Println("No student records to display.")
				continue
			}
			for _, s := range students {
				printStudentReport(s)
			}
		case "3":
			id, ok := readLine(reader, "Enter Student ID to search (or 'b' to go back): ")
			if !ok {
				continue
			}
			idx := findStudentIndex(students, id)
			if idx == -1 {
				fmt.Println("Student not found.")
			} else {
				printStudentReport(students[idx])
			}
		case "4":
			updateGrades(reader, students)
		case "5":
			showStatistics(students)
		case "6":
			fmt.Println("Exiting program.")
			return
		default:
			fmt.Println("Invalid choice. Enter 1 to 6.")
		}
	}
}
