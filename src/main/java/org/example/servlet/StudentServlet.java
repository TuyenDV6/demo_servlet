package org.example.servlet;

import org.example.entity.Student;
import org.example.service.DuplicateEmailException;
import org.example.service.StudentService;
import org.example.util.JsonUtil;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import jakarta.servlet.ServletException;

import java.io.IOException;
import java.util.Map;

@WebServlet("/api/students/*")
public class StudentServlet extends HttpServlet {

    private final StudentService studentService =
            new StudentService();

    private final ObjectMapper mapper =
            JsonUtil.MAPPER;

    // CREATE
    @Override
    protected void doPost(
            HttpServletRequest req,
            HttpServletResponse resp)
            throws ServletException, IOException {

        try {
            Student student =
                    mapper.readValue(
                            req.getInputStream(),
                            Student.class
                    );

            Student created = studentService.create(student);

            resp.setStatus(HttpServletResponse.SC_CREATED);

            writeJson(resp, created);

        } catch (JsonProcessingException e) {
            writeError(resp, 400, "Invalid JSON body");
        } catch (DuplicateEmailException e) {
            writeError(resp, 409, e.getMessage());
        } catch (IllegalArgumentException e) {
            writeError(resp, 400, e.getMessage());
        } catch (Exception e) {
            writeError(resp, 500, "Internal server error");
        }
    }

    // READ ALL
    @Override
    protected void doGet(
            HttpServletRequest req,
            HttpServletResponse resp)
            throws ServletException, IOException {

        try {
            String path = req.getPathInfo();

            if (path == null || path.equals("/")) {

                writeJson(resp, studentService.findAll());

            } else {

                Long id = parseId(path);

                Student student =
                        studentService.findById(id);

                if (student == null) {
                    writeError(resp, 404, "Student not found");
                    return;
                }

                writeJson(resp, student);
            }

        } catch (NumberFormatException e) {
            writeError(resp, 400, "Invalid student ID");
        } catch (Exception e) {
            writeError(resp, 500, "Internal server error");
        }
    }

    // UPDATE
    @Override
    protected void doPut(
            HttpServletRequest req,
            HttpServletResponse resp)
            throws ServletException, IOException {

        try {
            Long id = parseId(req.getPathInfo());

            Student input =
                    mapper.readValue(
                            req.getInputStream(),
                            Student.class
                    );

            Student updated =
                    studentService.update(id, input);

            if (updated == null) {
                writeError(resp, 404, "Student not found");
                return;
            }

            writeJson(resp, updated);

        } catch (NumberFormatException e) {
            writeError(resp, 400, "Invalid student ID");
        } catch (JsonProcessingException e) {
            writeError(resp, 400, "Invalid JSON body");
        } catch (DuplicateEmailException e) {
            writeError(resp, 409, e.getMessage());
        } catch (IllegalArgumentException e) {
            writeError(resp, 400, e.getMessage());
        } catch (Exception e) {
            writeError(resp, 500, "Internal server error");
        }
    }

    // DELETE
    @Override
    protected void doDelete(
            HttpServletRequest req,
            HttpServletResponse resp)
            throws ServletException, IOException {

        try {
            Long id = parseId(req.getPathInfo());

            boolean deleted = studentService.delete(id);

            if (!deleted) {
                writeError(resp, 404, "Student not found");
                return;
            }

            resp.setStatus(
                    HttpServletResponse.SC_NO_CONTENT
            );

        } catch (NumberFormatException e) {
            writeError(resp, 400, "Invalid student ID");
        } catch (Exception e) {
            writeError(resp, 500, "Internal server error");
        }
    }

    private Long parseId(String path) {

        if (path == null || !path.matches("/[0-9]+")) {
            throw new NumberFormatException();
        }

        return Long.parseLong(path.substring(1));
    }

    private void writeJson(
            HttpServletResponse resp,
            Object data) throws IOException {

        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");

        mapper.writeValue(resp.getOutputStream(), data);
    }

    private void writeError(
            HttpServletResponse resp,
            int status,
            String message) throws IOException {

        resp.setStatus(status);

        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");

        mapper.writeValue(
                resp.getOutputStream(),
                Map.of("error", message)
        );
    }
}