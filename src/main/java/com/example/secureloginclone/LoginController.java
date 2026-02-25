package com.example.secureloginclone;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import jakarta.servlet.http.HttpSession;
import java.util.Base64;

@Controller
public class LoginController {
    
    @GetMapping("/")
    public String home() {
        return "redirect:/login";
    }
    
    @GetMapping("/login")
    public String login(HttpSession session, Model model, 
                        @RequestParam(required = false) String intRetValue, 
                        @RequestParam(required = false) String msg,
                        jakarta.servlet.http.HttpServletResponse response) {
        // Prevent caching to fix "Back button shows error" issue
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        // 1. If already logged in, redirect to dashboard (prevents "Back" button issues)
        if (session.getAttribute("userid") != null) {
            return "redirect:/default";
        }

        // Process Error from DB (msg) OR PHP-style errors (intRetValue)
        String displayMsg = "";
        if (msg != null && !msg.isEmpty()) {
            try {
                displayMsg = new String(Base64.getDecoder().decode(msg));
            } catch (Exception e) {
                displayMsg = msg;
            }
        } else {
            displayMsg = processError(intRetValue);
        }
        model.addAttribute("msg", displayMsg);
        
        // Clear old session data (fresh login attempt)
        session.removeAttribute("salt");
        session.removeAttribute("itno");
        session.removeAttribute("mathAnswer");
        
        // Generate fresh session data (EXACT PHP page load)
        // Generate fresh session data (EXACT PHP page load)
        int itno = (int) (Math.random() * 1000) + 1;         // rand(1,1000)
        String salt = generateSalt(20);                      // randomPrefix(20)
        
        // Store in session (like PHP $_SESSION)
        session.setAttribute("itno", itno);
        session.setAttribute("salt", salt);
        
        // Pass to HTML (like PHP hidden fields)
        model.addAttribute("salt", salt);
        model.addAttribute("itno", itno);
        model.addAttribute("salt", salt);
        model.addAttribute("itno", itno);
        
        return "login";
    }

    @GetMapping("/logout")
    public String logout(HttpSession session) {
        session.invalidate();
        return "redirect:/login";
    }
    
    // PHP randomPrefix(20) EXACT clone
    private String generateSalt(int length) {
        String data = "AbcDE123IJKLMN67QRSTUVWXYZaBCdefghijklmn123opq45rs67tuv89wxyz0FGH45OP89";
        StringBuilder salt = new StringBuilder();
        for (int i = 0; i < length; i++) {
            int index = (int) (Math.random() * data.length());
            salt.append(data.charAt(index));
        }
        return salt.toString();
    }
    
    // PHP ProcessPage() error handling EXACT clone
    private String processError(String intRetValue) {
        if (intRetValue == null) return "";
        
        try {
            String value = new String(Base64.getDecoder().decode(intRetValue));
            switch (value) {
                case "0": return "User name and password does not match...";
                case "1": return "Maths answer is not correct";
                case "2": return "User name not found...";
                case "3": return "DB is not up is reflected, Please try later";
                case "4": return "Your account has de-activated.";
                case "5": return "User name is locked due to 5 failed login attempt. Try later...";
                case "6": return "This user is already logged in another session.";
                case "8": return "Error in Input data";
                case "9": return "Please login to continue.";
                default: return "User name and password does not match...";
            }
        } catch (Exception e) {
            return "";
        }
    }
}
