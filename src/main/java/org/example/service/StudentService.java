package org.example.service;

import org.example.dao.StudentDAO;
import org.example.entity.Student;

import java.util.List;
import java.util.Objects;

public class StudentService {

    private final StudentDAO studentDAO = new StudentDAO();

    public Student create(Student student) {

        validate(student);
        ensureEmailUnique(student.getEmail(), null);

        return studentDAO.save(student);
    }

    public List<Student> findAll() {
        return studentDAO.findAll();
    }

    public Student findById(Long id) {
        return studentDAO.findById(id);
    }

    public Student update(Long id, Student input) {

        Student existing = studentDAO.findById(id);

        if (existing == null) {
            return null;
        }

        validate(input);
        ensureEmailUnique(input.getEmail(), id);

        existing.setName(input.getName());
        existing.setEmail(input.getEmail());
        existing.setAge(input.getAge());

        return studentDAO.update(existing);
    }

    public boolean delete(Long id) {
        return studentDAO.delete(id);
    }

    private void ensureEmailUnique(String email, Long currentId) {
        Student other = studentDAO.findByEmail(email);

        if (other != null && !Objects.equals(other.getId(), currentId)) {
            throw new DuplicateEmailException(email);
        }
    }

    private void validate(Student student) {

        if (student == null) {
            throw new IllegalArgumentException("Request body is required");
        }

        if (student.getName() != null) {
            student.setName(student.getName().trim());
        }
        if (student.getEmail() != null) {
            student.setEmail(student.getEmail().trim());
        }

        if (student.getName() == null ||
                student.getName().isBlank()) {
            throw new IllegalArgumentException(
                    "Name cannot be empty"
            );
        }

        if (student.getName().length() > 100) {
            throw new IllegalArgumentException(
                    "Name must be at most 100 characters"
            );
        }

        if (student.getEmail() == null ||
                student.getEmail().isBlank()) {
            throw new IllegalArgumentException(
                    "Email cannot be empty"
            );
        }

        if (!student.getEmail().matches("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$")) {
            throw new IllegalArgumentException(
                    "Email is invalid"
            );
        }

        if (student.getAge() != null &&
                (student.getAge() < 0 || student.getAge() > 150)) {
            throw new IllegalArgumentException(
                    "Age must be between 0 and 150"
            );
        }
    }
}
