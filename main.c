#include <stddef.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>

#define FILE_NAME_LEN 128
#define ASM_LINE_LEN 128
#define HEX_CODE_LINE_LEN (4 + 1) 

int assemble(char *file_name);
int assemble_file(FILE *asm_fp, FILE *hex_fp);

int main(int argc, char **argv)
{
    if(argc < 2)
    {
        fprintf(stderr, "Need at least 1 .asm file\n");
        return 1;
    }

    for(size_t i = 1; i <= argc - 1; i++)
    {
        printf("******* Assembling %s\n", argv[i]);
        if(assemble(argv[i]) != 0)
        {
            return 1;
        }
    }
}

int get_asm_line_tokens(const char *line, char **tokens)
{
    int i = 0;
    int idx = 0;
    tokens[idx][0] = '\0';

    while(1)
    {
        if(line[i] == '\0' || line[i] == '\n')
        {
            break;
        }
        else if((line[i] != ',') && (line[i] != ' '))
        {
            strncat(tokens[idx], line + i, 1);
            i++;
        }
        else
        {
            idx++;
            tokens[idx][0] = '\0';
            while(line[i] == ',' || line[i] == ' ') i++;
        }
    }

    return idx + 1;
}

void get_opcode(const char *mnemonic, char *opcode)
{
    static const char *const mnemonics[] = {
        "NOP", "ADD", "SUB", "AND",
        "OR",  "XOR", "NOT", "SHL",
        "SHR", "LDI", "LD",  "ST",
        "JMP", "JZ",  "JC",  "HALT"
    };

    for (int i = 0; i < 16; i++) {
        if (strcmp(mnemonic, mnemonics[i]) == 0) {
            *opcode = i;
            return;
        }
    }

    *opcode = -1;
}

int get_hex_code_line(char *hex_line, char **tokens)
{
    unsigned char val;
    get_opcode(tokens[0], hex_line);
    int opcode = hex_line[0];
    if(opcode == -1)
    {
        perror("Invalid opcode");
        return -1;
    }

    if(opcode == 0 || opcode == 0xF)
    {
        hex_line[1] = 0;
        hex_line[2] = 0;
        hex_line[3] = 0;
    }
    else if(opcode > 0 && opcode <= 5)
    {
        val = atoi(tokens[1] + 1);
        val <<= 1;
        hex_line[1] = val;
        val = atoi(tokens[2] + 1);
        val <<= 1;
        hex_line[2] = val;
        hex_line[3] = 0;
    }
    else if(opcode > 5 && opcode <= 8)
    {
        val = atoi(tokens[1] + 1);
        val <<= 1;
        hex_line[1] = val;
        hex_line[2] = 0;
        hex_line[3] = 0;
    }
    else if(opcode > 8 && opcode <= 0xB)
    {
        val = atoi(tokens[1] + 1);
        val <<= 1;
        hex_line[1] = val;
        val = strtol(tokens[2], NULL, 0);
        int val_low = val & 0x0F;
        val >>= 4;
        hex_line[2] = val;
        hex_line[3] = val_low;
    }
    else if(opcode > 0xB && opcode <= 0xE)
    {
        hex_line[1] = 0;
        val = strtol(tokens[1], NULL, 0);
        int val_low = val & 0x0F;
        val >>= 4;
        hex_line[2] = val;
        hex_line[3] = val_low;
    }

    return 0;
}

int assemble_file(FILE *asm_fp, FILE *hex_fp)
{
    char asm_line[ASM_LINE_LEN] = {0};
    char hex_line[HEX_CODE_LINE_LEN] = {0};

    char **asm_tokens = calloc(ASM_LINE_LEN, sizeof(char*));
    for(size_t i = 0; i < ASM_LINE_LEN; i++)
    {
        asm_tokens[i] = calloc(ASM_LINE_LEN, sizeof(char));
    }

    while(feof(asm_fp) == 0)
    {
        if(fgets(asm_line, ASM_LINE_LEN, asm_fp) != NULL)
        {
            int tokens_parsed = get_asm_line_tokens(asm_line, asm_tokens);

            if(get_hex_code_line(hex_line, asm_tokens) != 0)
            {
                return -1;
            }

            if(fprintf(hex_fp, "%X%X%X%X\n", hex_line[0], hex_line[1], hex_line[2], hex_line[3]) < 0)
            {
                perror("could not write hex code to file");
                return -1;
            }
        }
    }

    for(size_t i = 0; i < ASM_LINE_LEN; i++)
    {
        free(asm_tokens[i]);
    }
    free(asm_tokens);
    return 0;
}

int assemble(char *file_name)
{
    FILE *asm_fp = fopen(file_name, "r");
    if(asm_fp == NULL)
    {
        fclose(asm_fp);
        perror("Cannot open .asm file");
        return -1;
    }

    char file_name_prefix[FILE_NAME_LEN] = {0};
    char *dot = strchr(file_name, '.');
    if(dot == NULL)
    {
        perror("Incorrect file name format");
        return -1;
    }
    strncpy(file_name_prefix, file_name, dot - file_name);
    char hex_code_file_name[FILE_NAME_LEN] = {0};
    sprintf(hex_code_file_name,"%s.hex", file_name_prefix);
    FILE *hex_fp = fopen(hex_code_file_name, "w");
    if(hex_fp == NULL)
    {
        fclose(asm_fp);
        fclose(hex_fp);
        perror("Could not create .hex file");
        return -1;
    }

    if(assemble_file(asm_fp, hex_fp) != 0)
    {
        fclose(asm_fp);
        fclose(hex_fp);
        perror("Could not assemble file");
        return -1;
    }

    fclose(asm_fp);
    fclose(hex_fp);
    return 0;
}