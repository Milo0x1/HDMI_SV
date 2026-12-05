package video_modes_pkg;

    typedef struct packed {
        int unsigned h_act, h_fp, h_sync, h_bp;
        int unsigned v_act, v_fp, v_sync, v_bp;
        bit          h_pol;
        bit          v_pol;
        int unsigned f_pix;
    } timing_t;

    function automatic timing_t get_timing(input int unsigned w, h, hz);
        timing_t t = '0;
        if      (w == 640  && h == 480  && hz == 60) t = '{ 640,  16,  96,  48,  480, 10, 2, 33, 1'b0, 1'b0,  25_175_000};
        else if (w == 800  && h == 600  && hz == 60) t = '{ 800,  40, 128,  88,  600,  1, 4, 23, 1'b1, 1'b1,  40_000_000};
        else if (w == 1280 && h == 720  && hz == 60) t = '{1280, 110,  40, 220,  720,  5, 5, 20, 1'b1, 1'b1,  74_250_000};
        else if (w == 1280 && h == 720  && hz == 50) t = '{1280, 440,  40, 220,  720,  5, 5, 20, 1'b1, 1'b1,  74_250_000};
        else if (w == 1920 && h == 1080 && hz == 60) t = '{1920,  88,  44, 148, 1080,  4, 5, 36, 1'b1, 1'b1, 148_500_000};
        else if (w == 1920 && h == 1080 && hz == 50) t = '{1920, 528,  44, 148, 1080,  4, 5, 36, 1'b1, 1'b1, 148_500_000};
        else if (w == 1920 && h == 1080 && hz == 30) t = '{1920,  88,  44, 148, 1080,  4, 5, 36, 1'b1, 1'b1,  74_250_000};
        return t;
    endfunction

    function automatic int unsigned h_total(input timing_t t);
        return t.h_act + t.h_fp + t.h_sync + t.h_bp;
    endfunction

    function automatic int unsigned v_total(input timing_t t);
        return t.v_act + t.v_fp + t.v_sync + t.v_bp;
    endfunction

    function automatic logic [31:0] mmcm_calc(input longint fin, input longint fout);
        longint      best_err = -1;
        logic [31:0] best     = '0;
        longint      pfd, vco, o8, ach, err;
        for (longint d = 1; d <= 10; d++) begin
            pfd = fin / d;
            if (pfd < 64'd10_000_000 || pfd > 64'd450_000_000) continue;
            for (longint m8 = 16; m8 <= 512; m8++) begin
                vco = fin * m8 / (8 * d);
                if (vco < 64'd600_000_000 || vco > 64'd1_200_000_000) continue;
                o8 = (2 * fin * m8 / (d * fout) + 1) / 2;
                if (o8 < 16 || o8 > 1024) continue;
                ach = fin * m8 / (d * o8);
                err = (ach > fout) ? ach - fout : fout - ach;
                if (best_err < 0 || err < best_err) begin
                    best_err = err;
                    best     = {8'(d), 12'(m8), 12'(o8)};
                end
            end
        end
        return best;
    endfunction

endpackage