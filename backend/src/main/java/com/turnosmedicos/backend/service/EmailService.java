package com.turnosmedicos.backend.service;

import com.turnosmedicos.backend.entity.Turno;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.MailException;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Service;

import java.time.format.DateTimeFormatter;

@Service
public class EmailService {
    private static final Logger log = LoggerFactory.getLogger(EmailService.class);
    private static final DateTimeFormatter FORMATO_FECHA = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    private static final DateTimeFormatter FORMATO_HORA = DateTimeFormatter.ofPattern("HH:mm");

    private final JavaMailSender mailSender;

    @Value("${spring.mail.username}")
    private String remitente;

    public EmailService(JavaMailSender mailSender) {
        this.mailSender = mailSender;
    }

    public void enviarCorreoRecuperacion(String destinatario, String token) {
        SimpleMailMessage mensaje = new SimpleMailMessage();
        mensaje.setFrom(remitente);
        mensaje.setTo(destinatario);
        mensaje.setSubject("Recuperación de contraseña - NEXA Salud");
        mensaje.setText("Usá este código para restablecer tu contraseña: " + token
                + "\n\nEste código vence en 30 minutos. Si no pediste este cambio, ignorá este mensaje.");
        mailSender.send(mensaje);
    }

    // GDT-120: avisa al paciente que su turno se canceló. Si no tiene email o el
    // envío falla, solo queda en el log: la cancelación ya se guardó y no se revierte.
    public void enviarCorreoCancelacion(Turno turno) {
        String destinatario = turno.getPaciente().getEmail();
        if (destinatario == null || destinatario.isBlank()) {
            return;
        }

        String motivo = turno.getMotivoCancelacion();
        String lineaMotivo = (motivo == null || motivo.isBlank()) ? "" : "Motivo: " + motivo + "\n";

        SimpleMailMessage mensaje = new SimpleMailMessage();
        mensaje.setFrom(remitente);
        mensaje.setTo(destinatario);
        mensaje.setSubject("Turno cancelado - NEXA Salud");
        mensaje.setText("Hola, " + turno.getPaciente().getNombreApellido() + ".\n\n"
                + "Tu turno del " + turno.getFecha().format(FORMATO_FECHA)
                + " a las " + turno.getHora().format(FORMATO_HORA)
                + " con " + turno.getMedico().getNombreApellido() + " fue cancelado.\n"
                + lineaMotivo
                + "\nPodés reservar un nuevo turno desde NEXA Salud.");

        try {
            mailSender.send(mensaje);
        } catch (MailException e) {
            log.warn("No se pudo enviar el email de cancelación del turno {}: {}", turno.getId(), e.getMessage());
        }
    }
}