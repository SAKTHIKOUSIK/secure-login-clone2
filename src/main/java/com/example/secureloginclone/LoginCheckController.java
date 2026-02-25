package com.example.secureloginclone;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import jakarta.servlet.http.HttpSession;
import java.util.Base64;


import org.slf4j.Logger;
import org.slf4j.LoggerFactory;




@Controller
public class LoginCheckController {
    
    @Autowired
    private UserRepository userRepository;
    
    @PostMapping("/logincheck")
    public String logincheck(
            @RequestParam String txtName,
            @RequestParam String txtPassword,
            @RequestParam String hdnSalt,
            @RequestParam int hdnItNo,
            HttpSession session,
            jakarta.servlet.http.HttpServletRequest request
    ) {
        String sessionId = session.getId();
        String ipAddress = request.getRemoteAddr();
        
        String resultMsg = userRepository.loginVerify(txtName, txtPassword, hdnSalt, hdnItNo, sessionId, ipAddress);
        
        if ("Success".equals(resultMsg)) {
            session.setAttribute("userid", txtName);
            return "redirect:/default";
        }
        
        return "redirect:/login?msg=" + Base64.getEncoder().encodeToString(resultMsg.getBytes());
    }
    
    @GetMapping("/default")
    public String dashboard(HttpSession session) {
        if (session.getAttribute("userid") == null) {
            return "redirect:/login?intRetValue=" + Base64.getEncoder().encodeToString("9".getBytes());
        }
        return "default";
    }
}
