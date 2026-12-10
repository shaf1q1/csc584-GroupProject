package com.residencevoice.controller;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Servlet to serve uploaded damage evidence images reliably from the server folder.
 */
@WebServlet(name = "ImageServlet", urlPatterns = {"/ImageServlet"})
public class ImageServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String fileName = request.getParameter("name");
        if (fileName == null || fileName.trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        // Prevent directory traversal
        fileName = new File(fileName).getName();

        String uploadPath = getServletContext().getRealPath("/uploads");
        File imageFile = (uploadPath != null) ? new File(uploadPath, fileName) : null;

        // Fallback to user home folder if getRealPath is null
        if (imageFile == null || !imageFile.exists()) {
            String homePath = System.getProperty("user.home") + File.separator + "ResidenceVoice_Uploads";
            imageFile = new File(homePath, fileName);
        }

        if (imageFile.exists() && imageFile.isFile()) {
            String mimeType = getServletContext().getMimeType(imageFile.getName());
            if (mimeType == null) {
                mimeType = "image/jpeg";
            }
            response.setContentType(mimeType);
            Files.copy(imageFile.toPath(), response.getOutputStream());
        } else {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }
}