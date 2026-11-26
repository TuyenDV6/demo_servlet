package org.example.dao;

import org.example.config.HibernateUtil;
import org.example.entity.Student;

import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.List;

public class StudentDAO {

    // CREATE
    public Student save(Student student) {
        Transaction transaction = null;

        try (Session session =
                     HibernateUtil.getSessionFactory().openSession()) {

            transaction = session.beginTransaction();

            session.persist(student);

            transaction.commit();

            return student;

        } catch (Exception e) {
            if (transaction != null && transaction.isActive()) {
                transaction.rollback();
            }
            throw e;
        }
    }

    // READ ALL
    public List<Student> findAll() {


        try (Session session =
                     HibernateUtil.getSessionFactory().openSession()) {

            return session.createQuery(
                    "FROM Student ORDER BY id", Student.class
            ).list();
        }
    }

    // READ BY EMAIL
    public Student findByEmail(String email) {
        try (Session session =
                     HibernateUtil.getSessionFactory().openSession()) {

            return session.createQuery(
                            "FROM Student WHERE lower(email) = lower(:email)",
                            Student.class)
                    .setParameter("email", email)
                    .uniqueResult();
        }
    }

    // READ BY ID
    public Student findById(Long id) {
        try (Session session =
                     HibernateUtil.getSessionFactory().openSession()) {

            return session.get(Student.class, id);
        }
    }

    // UPDATE
    public Student update(Student student) {
        Transaction transaction = null;

        try (Session session =
                     HibernateUtil.getSessionFactory().openSession()) {

            transaction = session.beginTransaction();

            Student updated = session.merge(student);

            transaction.commit();

            return updated;

        } catch (Exception e) {
            if (transaction != null && transaction.isActive()) {
                transaction.rollback();
            }
            throw e;
        }
    }

    // DELETE
    public boolean delete(Long id) {
        Transaction transaction = null;

        try (Session session =
                     HibernateUtil.getSessionFactory().openSession()) {

            transaction = session.beginTransaction();

            Student student = session.get(Student.class, id);

            if (student == null) {
                transaction.commit();
                return false;
            }

            session.remove(student);

            transaction.commit();

            return true;

        } catch (Exception e) {
            if (transaction != null && transaction.isActive()) {
                transaction.rollback();
            }
            throw e;
        }
    }
}