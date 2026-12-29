#include <stddef.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <ctype.h>

#define FILE_NAME_LEN 128
#define ASM_LINE_LEN 128
#define HEX_CODE_LINE_LEN (4 + 1)
#define MAX_INSTRUCTIONS 256
#define MAX_LITERAL_VAL 255

int assemble(const char *file_name);

/**
 * @brief Holds tokens in a line and the number of tokens in such line
 */
typedef struct
{
    char **tokens;
    size_t count;
} token_line_t;

/**
 * @brief Holds labels and mem addr of the subsequent asm
 */
typedef struct
{
    char *label;
    size_t mem_addr;
} symbol_t;

int main(int argc, char **argv)
{
    if (argc < 2)
    {
        fprintf(stderr, "Need at least 1 .asm file\n");
        return 1;
    }

    for (size_t i = 1; i <= argc - 1; i++)
    {
        if (assemble(argv[i]) != 0)
            return 1;
    }

    return 0;
}

/**
 * @brief parses an asm line for tokens and flag as label if applicable
 * 
 * Delimits white space, commas, null term, and colon
 * 
 * @param[in]   line asm line
 * @param[out]  tokens list of cstring where tokens will be placed. Each token occupies an entry of the array.
 * @param[out]  is_label identifies if a token is a label
 * 
 * @returns tokens count
 */
int get_asm_line_tokens(const char *line, char **tokens, int *is_label)
{
    if (strlen(line) == 0)
        return 0;

    *is_label = 0;
    int i = 0;
    int idx = 0;
    tokens[idx][0] = '\0';

    while (isspace((unsigned char)line[i]) && (line[i] != '\n' || line[i] != '\0'))
        i++;

    while (1)
    {
        if (line[i] == '\0' || line[i] == '\n' || line[i] == ';')
        {
            break;
        }
        else if (line[i] == ':')
        {
            *is_label = 1;
            break;
        }
        else if ((line[i] != ',') && (!isspace((unsigned char)line[i])))
        {
            strncat(tokens[idx], line + i, 1);
            i++;
        }
        else
        {
            idx++;
            tokens[idx][0] = '\0';
            while (line[i] == ',' || isspace((unsigned char)line[i]))
                i++;
        }
    }

    return idx + (tokens[idx][0] != '\0');
}

/**
 * @brief gets opcode based on mnemonic based on ISA @ref README.md
 * 
 * @param[in]   mnemonic asm command token
 * @param[out]  opcode command as opcode, @p opcode = -1 if unknown
 */
void get_opcode(const char *mnemonic, char *opcode)
{
    static const char *const mnemonics[] = {
        "NOP", "ADD", "SUB", "AND",
        "OR", "XOR", "NOT", "SHL",
        "SHR", "LDI", "LD", "ST",
        "JMP", "JZ", "JC", "HALT"};

    for (int i = 0; i < 16; i++)
    {
        if (strcmp(mnemonic, mnemonics[i]) == 0)
        {
            *opcode = i;
            return;
        }
    }

    *opcode = -1;
}

/**
 * @brief parses token for register number
 * 
 * @param[out]  val parsed reg val will be put here
 * @param[in]   reg reg as token
 * 
 * @retval 0 success
 * @retval -1 invalid format or 7 < @p val < 0
 */
int parse_reg(unsigned int *val, const char *reg)
{
    if (strlen(reg) != 2)
    {
        return -1;
    }
    char *endptr;
    *val = strtol(reg + 1, &endptr, 10);
    if (!(*val <= 7) || endptr == reg + 1 || reg[0] != 'R')
    {
        return -1;
    }

    return 0;
}

/**
 * @brief parses literal values
 * 
 * @param[out]  val parsed literals will be put here
 * @param[in]   str literal value as string
 * 
 * @retval 0 success
 * @retval -1 invalid format, > @p MAX_LITERAL_VAL, or any non integral type within bound
 */
int parse_literal(unsigned int *val, const char *str)
{
    char *endptr;
    long parsed = strtol(str, &endptr, 0);

    if (endptr == str || *endptr != '\0' ||
        parsed < 0 || parsed > MAX_LITERAL_VAL)
    {
        return -1;
    }

    *val = parsed;
    return 0;
}

/**
 * @brief converts label to mem_addr
 * 
 * Iterates @p symbols and look up mem_addr coresponding to @p str
 * 
 * @param[out]  val mem_addr will be placed here
 * @param[in]   str the label
 * @param[in]   symbols array of labels and mem_addr
 * 
 * @retval 0 label and mem_addr found
 * @retval -1 not found 
 */
int parse_label(unsigned int *val, const char *str, symbol_t *symbols)
{
    for (int i = 0; i < MAX_INSTRUCTIONS; i++)
    {
        if (strcmp(symbols[i].label, str) == 0)
        {
            *val = symbols[i].mem_addr;
            return 0;
        }
    }

    return -1;
}

/**
 * @brief convert tokens to hex code based on ISA \ref README.md
 * 
 * JMP, JZ, and JC calls parse_label()
 * 
 * @param[out]  hex_line hex code representation of the asm line
 * @param[in]   tokens tokenized asm line
 * @param[in]   tokens_count number of tokens in @p tokens
 * @param[in]   symbols array of encountered labels and mem_addr
 * 
 * @retval 0 success
 * @retval -1 failure
 */
int get_hex_code_line(char *hex_line, char **tokens, int tokens_count, symbol_t *symbols)
{
    unsigned int val;
    get_opcode(tokens[0], hex_line);
    int opcode = hex_line[0];
    if (opcode == -1)
    {
        fprintf(stderr, "Invalid opcode\n");
        return -1;
    }

    if (opcode == 0 || opcode == 0xF)
    {
        if (tokens_count != 1)
        {
            return -1;
        }

        hex_line[1] = 0;
        hex_line[2] = 0;
        hex_line[3] = 0;
    }
    else if (opcode > 0 && opcode <= 5)
    {
        if (tokens_count != 3 || parse_reg(&val, tokens[1]) != 0)
        {
            return -1;
        }
        val <<= 1;
        hex_line[1] = val;
        if (parse_reg(&val, tokens[2]) != 0)
        {
            return -1;
        }
        val <<= 1;
        hex_line[2] = val;
        hex_line[3] = 0;
    }
    else if (opcode > 5 && opcode <= 8)
    {
        if (tokens_count != 2 || parse_reg(&val, tokens[1]) != 0)
        {
            return -1;
        }
        val <<= 1;
        hex_line[1] = val;
        hex_line[2] = 0;
        hex_line[3] = 0;
    }
    else if (opcode > 8 && opcode <= 0xB)
    {
        if (tokens_count != 3 || parse_reg(&val, tokens[1]) != 0)
        {
            return -1;
        }
        val <<= 1;
        hex_line[1] = val;
        if (parse_literal(&val, tokens[2]) != 0)
        {
            return -1;
        }
        int val_low = val & 0x0F;
        val >>= 4;
        hex_line[2] = val;
        hex_line[3] = val_low;
    }
    else if (opcode > 0xB && opcode <= 0xE)
    {
        if (tokens_count != 2)
        {
            return -1;
        }
        if(parse_label(&val, tokens[1], symbols) != 0)
        {
            if(parse_literal(&val, tokens[1]) != 0)
            {
                return -1;
            }
        }
        hex_line[1] = 0;
        int val_low = val & 0x0F;
        val >>= 4;
        hex_line[2] = val;
        hex_line[3] = val_low;
    }

    return 0;
}

/**
 * @brief checks if a label is already being used
 * 
 * @param[in] symbols ptr to symbols array
 * @param[in] label ptr to label cstring
 * 
 * @retval 1 label encoutered
 * @retval 0 label not encoutered
 */
int is_label_used(symbol_t *symbols, const char* label)
{
    for (int i = 0; i < MAX_INSTRUCTIONS; i++)
    {
        if(strcmp(symbols[i].label, label) == 0)
        {
            return 1;
        }
    }

    return 0;
}

/**
 * @brief free heap alloc asm tokens
 * 
 * @param[in] asm_token ptr to a heap alloc token_line
 */
void free_asm_token(token_line_t *asm_token)
{
    for (size_t j = 0; j < ASM_LINE_LEN; j++)
    {
        free(asm_token->tokens[j]);
    }
}

/**
 * @brief free heap alloc asm tokens array
 * 
 * @param[in] asm_tokens ptr to an array of token_lines
 */
void free_asm_tokens(token_line_t **asm_tokens)
{
    for (size_t i = 0; i < ASM_LINE_LEN; i++)
    {
        for (size_t j = 0; j < ASM_LINE_LEN; j++)
        {
            free(asm_tokens[i]->tokens[j]);
        }
        free(asm_tokens[i]->tokens);
        free(asm_tokens[i]);
    }
    free(asm_tokens);
}

/**
 * @brief free heap alloc symbols array
 * 
 * @param[in] symbols ptr to array of symbols
 */
void free_symbols(symbol_t *symbols)
{
    for (int i = 0; i < MAX_INSTRUCTIONS; i++)
    {
        free(symbols[i].label);
    }
}

/**
 * @brief driver code for two-pass assembler process
 * 
 * First pass iterates and tokenizes each .asm line
 * and store corresponding labels and mem_addr.
 * Second pass replaces labels with mem_addr and and generate hex code. 
 * 
 * @param[in] asm_fp asm file pointer 
 * @param[in] hex_fp hex file pointer 
 * 
 * @retval 0 success
 * @retval -1 failure
 */
int assemble_file(FILE *asm_fp, FILE *hex_fp)
{
    char asm_line[ASM_LINE_LEN] = {0};
    char hex_line[HEX_CODE_LINE_LEN] = {0};

    symbol_t symbols[MAX_INSTRUCTIONS];
    for (int i = 0; i < MAX_INSTRUCTIONS; i++)
    {
        symbols[i].label = calloc(ASM_LINE_LEN, sizeof(char));
    }

    token_line_t asm_token_temp;
    asm_token_temp.tokens = calloc(ASM_LINE_LEN, sizeof(char *));
    for (size_t j = 0; j < ASM_LINE_LEN; j++)
    {
        asm_token_temp.tokens[j] = calloc(ASM_LINE_LEN, sizeof(char));
    }

    token_line_t **asm_tokens = calloc(MAX_INSTRUCTIONS, sizeof(token_line_t *));
    for (size_t i = 0; i < MAX_INSTRUCTIONS; i++)
    {
        asm_tokens[i] = calloc(1, sizeof(token_line_t));
        asm_tokens[i]->tokens = calloc(ASM_LINE_LEN, sizeof(char *));
        for (size_t j = 0; j < ASM_LINE_LEN; j++)
        {
            asm_tokens[i]->tokens[j] = calloc(ASM_LINE_LEN, sizeof(char));
        }
    }

    int is_label = 0;

    size_t mem_addr = 0;
    size_t symbol_idx = 0;

    while (fgets(asm_line, ASM_LINE_LEN, asm_fp) != NULL)
    {
        int tokens_count = get_asm_line_tokens(asm_line, asm_token_temp.tokens, &is_label);

        if (tokens_count == 0)
        {
            continue;
        }

        if (mem_addr >= MAX_INSTRUCTIONS)
        {
            fprintf(stderr, "Reached max number of instructions (256)\n");
            free_asm_tokens(asm_tokens);
            free_asm_token(&asm_token_temp);
            free_symbols(symbols);
            return -1;
        }

        for(int i = 0; i < ASM_LINE_LEN; i++)
        {
            strncpy(asm_tokens[mem_addr]->tokens[i], asm_token_temp.tokens[i], ASM_LINE_LEN);
        }
        asm_tokens[mem_addr]->count = tokens_count;

        if (is_label == 1)
        {
            const char *label = asm_tokens[mem_addr]->tokens[0];
            if(is_label_used(symbols, label) == 1)
            {
                fprintf(stderr, "Symbol %s declared more than one time\n", label);
                return -1;
            }
            strncpy(symbols[symbol_idx].label, label, ASM_LINE_LEN);
            symbols[symbol_idx].mem_addr = mem_addr;
            symbol_idx++;
            continue;
        }

        asm_tokens[mem_addr]->count = tokens_count;

        mem_addr++;
    }

    (symbol_idx > 0) && printf("Found the following symbols:\n");
    for(int i = 0; i < symbol_idx; i++)
    {
        printf("\tLabel: %s \tMem addr: %zu\n", symbols[i].label, symbols[i].mem_addr);
    }

    for (size_t mem_addr_i = 0; mem_addr_i < mem_addr; mem_addr_i++)
    {
        if (get_hex_code_line(hex_line, asm_tokens[mem_addr_i]->tokens, asm_tokens[mem_addr_i]->count, symbols) != 0)
        {
            free_asm_tokens(asm_tokens);
            free_asm_token(&asm_token_temp);            
            free_symbols(symbols);
            printf("could not get hex code line\n");
            return -1;
        }

        if (fprintf(hex_fp, "%X%X%X%X\n", hex_line[0], hex_line[1], hex_line[2], hex_line[3]) < 0)
        {
            fprintf(stderr, "could not write hex code to file\n");
            free_asm_tokens(asm_tokens);
            free_asm_token(&asm_token_temp);
            free_symbols(symbols);
            return -1;
        }
    }

    free_asm_tokens(asm_tokens);
    free_asm_token(&asm_token_temp);
    free_symbols(symbols);
    return 0;
}

/**
 * @brief assembly entrypoint for each .asm file.
 * opens .asm and create coresponding .hex
 * 
 * @param[in] file_name
 * @retval 0 success
 * @retval -1 failure
*/
int assemble(const char *file_name)
{
    char *dot = strstr(file_name, ".asm");
    if (dot == NULL)
    {
        fprintf(stderr, "Incorrect file name format\n");
        return -1;
    }

    FILE *asm_fp = fopen(file_name, "r");
    if (asm_fp == NULL)
    {
        fprintf(stderr, "Cannot open .asm file\n");
        return -1;
    }

    char file_name_prefix[FILE_NAME_LEN] = {0};
    strncpy(file_name_prefix, file_name, dot - file_name);
    char hex_code_file_name[FILE_NAME_LEN] = {0};
    sprintf(hex_code_file_name, "%s.hex", file_name_prefix);
    FILE *hex_fp = fopen(hex_code_file_name, "w");
    if (hex_fp == NULL)
    {
        fclose(asm_fp);
        fprintf(stderr, "Could not create .hex file\n");
        return -1;
    }

    printf("\n\n******* Assembling %s\n", file_name);
    if (assemble_file(asm_fp, hex_fp) != 0)
    {
        fclose(asm_fp);
        fclose(hex_fp);
        fprintf(stderr, "Could not assemble file\n");
        return -1;
    }

    fclose(asm_fp);
    fclose(hex_fp);
    printf("******* Successfully assembled\n");

    return 0;
}